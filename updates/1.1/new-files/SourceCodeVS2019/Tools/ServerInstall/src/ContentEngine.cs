using System;
using System.Collections.Concurrent;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;

namespace ServerInstall
{
    /// <summary>
    /// Adds the chosen content to an installed server: our own additions and, taken from the user's official game or the
    /// patch server, zones, quests, characters, items, skills and graphics. Everything is prepared in a work folder first;
    /// then files and database change together, with a backup that Undo puts back.
    /// </summary>
    internal sealed class ContentEngine
    {
        public const string Folder = "_Content";
        static readonly string[] Lang = { "tw", "cn", "enus", "de", "eneu", "jp", "kr", "br", "tr", "vn", "ru", "th", "fr", "id", "es", "ph", "ae", "pl", "pt", "saes", "enar", "sapt", "it" };
        static readonly Encoding Win = Encoding.GetEncoding(1252);

        public string Game, Dev, SqlServer, SqlUser, SqlPassword, Database = "ObjectData", GlobalDb = "ROM_GlobalDB", Source;   // Source: folder of the official game, "" = patch server
        public bool NoSql;
        public Action<string> Log = s => { };
        public Action<string, double> Activity = (s, p) => { };
        public CancellationToken Cancel;
        public readonly List<string> Notes = new List<string>();
        readonly Recipe R;
        Official off;
        string run, work;                       // <game>\_Content\<time>\  and its work folder
        SqlConnection con;
        SqlTransaction tx;

        public ContentEngine(Recipe r) { R = r; }

        void Note(string s) { lock (Notes) Notes.Add(s); Log("! " + s); }

        // ------------------------------------------------------------------ what belongs together

        /// <summary>Everything except our own additions needs the official game.</summary>
        public static bool NeedsOfficial(IEnumerable<string> units) { return units.Any(u => !u.StartsWith("own_")); }

        /// <summary>The unit in the selection list that a group of the recipe belongs to.</summary>
        public static string UnitOf(string group)
        {
            if (group.StartsWith("qnpc")) return "quest" + group.Substring(4);
            if (group == "effect") return "skill";
            if (group == "upd_gfx") return "upd_item";      // the looks of existing objects follow their values
            return group;
        }

        /// <summary>A filled zone needs the zone itself, its quests and the scripts.</summary>
        public static IEnumerable<string> Needs(string unit)
        {
            int z;
            if (!unit.StartsWith("own_fill") || !int.TryParse(unit.Substring(8), out z)) yield break;
            yield return "z" + z;
            if (z < 100) yield return "quest" + z;
            yield return "own_fights";
        }

        /// <summary>Every group that can be chosen.</summary>
        public static List<string> Units(Recipe r)
        {
            return r.Tables.Values.SelectMany(t => t.Rows).Select(x => UnitOf(x.Group)).Concat(r.Files.Select(x => x.Group)).Concat(r.Own.Select(x => x.Unit)).Concat(r.Spawns.Select(x => x[0])).Concat(new[] { "upd_text", "own_zones" })
                .Where(x => x != "base" && x != "auto" && x != "map" && x != "wdb").Distinct().ToList();
        }

        /// <summary>A new entry, or one that was only an empty placeholder before.</summary>
        public static bool IsNew(Recipe.Row r) { return r.T.Map.Count > 0 && (r.Kind == 'N' || (r.Kind == 'U' && r.Group != "base" && !r.Group.StartsWith("upd_"))); }

        // ------------------------------------------------------------------ install

        /// <summary>units: chosen groups; "row:table.db:id" chooses single entries.</summary>
        public void Install(ICollection<string> units)
        {
            var u = new HashSet<string>(units.Where(x => !x.StartsWith("row:")), StringComparer.OrdinalIgnoreCase);
            var single = new HashSet<string>(units.Where(x => x.StartsWith("row:")).Select(x => x.Substring(4)), StringComparer.OrdinalIgnoreCase);
            bool official = single.Count > 0 || NeedsOfficial(u);
            foreach (var x in u.ToList()) foreach (var y in Needs(x)) { u.Add(y); official = true; }
            CheckFree();
            run = Path.Combine(Game, Folder, DateTime.Now.ToString("yyyyMMdd-HHmmss"));
            work = Path.Combine(run, "work");
            Directory.CreateDirectory(work);
            var put = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);       // target -> prepared file
            var rows = new HashSet<Recipe.Row>();
            var texts = new Dictionary<string, Dictionary<string, string>>();                 // language -> key -> text (for SQL)
            var skipped = new HashSet<string>();
            try
            {
                if (!NoSql) Connect();
                if (official)
                {
                    Say(T.Get("c.a.source"), 0);
                    off = new Official(Source) { Cancel = Cancel };
                }
                Choose(u, single, official, rows);
                Say(T.F("c.a.tables", rows.Count), 0.05);
                Tables(rows, put, skipped);
                Say(T.Get("c.a.texts"), 0.15);
                Texts(u, official, rows, skipped, put, texts);
                if (official) { Say(T.Get("c.a.files"), 0.25); Files(u, put); }
                Zones(u, put);
                OwnFiles(u, official, put);
                Cancel.ThrowIfCancellationRequested();
                Commit(u, official, rows, skipped, texts, put);
                var done = new HashSet<string>(Installed(Game));
                done.UnionWith(units);
                File.WriteAllLines(Path.Combine(Game, Folder, "installed.txt"), done.OrderBy(x => x));
            }
            catch
            {
                try { if (tx != null) tx.Rollback(); } catch { }
                throw;
            }
            finally
            {
                tx = null;
                if (con != null) { con.Dispose(); con = null; }
                try { if (Directory.Exists(work)) Directory.Delete(work, true); } catch { }
                try { if (Directory.Exists(run) && !Directory.EnumerateFileSystemEntries(run).Any()) Directory.Delete(run); } catch { }
            }
            Activity(T.Get("c.a.done"), 1);
            Log("Done.");
        }

        void Say(string s, double p) { Cancel.ThrowIfCancellationRequested(); Log(s); Activity(s, p); }

        public static string[] Installed(string game)
        {
            var f = Path.Combine(game, Folder, "installed.txt");
            return File.Exists(f) ? File.ReadAllLines(f) : new string[0];
        }

        /// <summary>The game and the editor keep files open; the servers may run, they read the tables again after a restart.</summary>
        void CheckFree()
        {
            if (!File.Exists(Path.Combine(Game, @"Resource\Client.exe")) || !File.Exists(Path.Combine(Game, @"Server\Global.ini"))) throw new StepFailed(T.F("c.e.nodev", Game));
            foreach (var n in new[] { "Client", "ObjectSoul", "CreatorStudio40", "Zone", "World" })
                foreach (var p in Process.GetProcessesByName(n))
                {
                    string f = null;
                    try { f = p.MainModule.FileName; } catch { }
                    bool here = f == null || f.StartsWith(Game.TrimEnd('\\') + "\\", StringComparison.OrdinalIgnoreCase) || (n != "Client" && n != "Zone" && n != "World" && Dev != null && f.StartsWith(Dev.TrimEnd('\\') + "\\", StringComparison.OrdinalIgnoreCase));
                    if (here) throw new StepFailed(T.F("c.e.running", n));
                }
        }

        void Choose(HashSet<string> u, HashSet<string> single, bool official, HashSet<Recipe.Row> rows)
        {
            var all = R.Tables.Values.SelectMany(t => t.Rows).ToList();
            bool zones = u.Any(x => x.StartsWith("z") || x == "upd_zone");
            foreach (var r in all)
            {
                var g = UnitOf(r.Group);
                bool own = g.StartsWith("own_");
                if (own ? u.Contains(g) : official && (g == "base" || u.Contains(g) || (g == "map" && zones) || single.Contains(r.Key))) rows.Add(r);
            }
            if (!official) return;
            // everything chosen: also what nothing refers to
            var groups = all.Select(r => UnitOf(r.Group)).Where(g => g != "auto" && g != "base" && g != "map" && !g.StartsWith("own_")).Distinct();
            if (groups.All(u.Contains)) { foreach (var r in all) if (r.Group == "auto") rows.Add(r); return; }
            // otherwise add what the chosen rows refer to: images, effects, loot, shops, sets ...
            var fresh = new Dictionary<int, Recipe.Row>();
            foreach (var r in all) if (IsNew(r) && r.Id > 100000) fresh[r.Id] = r;
            // who is placed in the world must exist
            var placed = new HashSet<int>(R.Spawns.Where(sp => u.Contains(sp[0])).Select(sp => int.Parse(sp[2])));
            foreach (var r in all) if (placed.Contains(r.Id) && (r.T.Name == "npcobject.db" || r.T.Name == "questnpcobject.db")) rows.Add(r);
            var queue = new Queue<Recipe.Row>(rows.Where(r => r.Kind == 'N' || r.Kind == 'U'));
            int before = rows.Count;
            while (queue.Count > 0)
            {
                var r = queue.Dequeue();
                byte[] d;
                if (r.Id < 100000 || !OffTable(r.T).Rows.TryGetValue(r.Id, out d)) continue;
                for (int i = 4; i + 4 <= d.Length; i += 4)
                {
                    Recipe.Row x;
                    int v = BitConverter.ToInt32(d, i);
                    if (v > 100000 && fresh.TryGetValue(v, out x) && rows.Add(x)) queue.Enqueue(x);
                }
            }
            Log("Chosen rows: " + before + ", referenced by them: " + (rows.Count - before));
        }

        // ------------------------------------------------------------------ tables

        readonly ConcurrentDictionary<string, Table> offTables = new ConcurrentDictionary<string, Table>();
        readonly Dictionary<string, Table> newTables = new Dictionary<string, Table>(StringComparer.OrdinalIgnoreCase);

        Table OffTable(Recipe.TableDef t)
        {
            return offTables.GetOrAdd(t.Name, n =>
            {
                var a = new Table(off.Data("data\\" + n), n);
                if (a.Size != t.OffSize || Crc.Of(a.Tail) != t.OffTail) throw new StepFailed(T.F("c.e.newer", n));
                return a;
            });
        }

        string DataFile(string n) { return Path.Combine(Game, @"Resource\data", n); }

        string Work(string name) { var f = Path.Combine(work, name); Directory.CreateDirectory(Path.GetDirectoryName(f)); return f; }

        void Tables(HashSet<Recipe.Row> rows, Dictionary<string, string> put, HashSet<string> skipped)
        {
            int newer = 0;
            Official.Run(rows.GroupBy(r => r.T).ToList(), g =>
            {
                var t = g.Key;
                var own = new Table(File.ReadAllBytes(DataFile(t.Name)), t.Name);
                if (own.Size != t.Size) throw new StepFailed(T.F("c.e.format", t.Name));
                var a = g.Any(r => r.Kind == 'N' || (r.Kind == 'U' && r.Ops != "")) ? OffTable(t) : null;
                var done = new Dictionary<int, byte[]>();
                var bad = new List<int>();
                foreach (var r in g)
                {
                    byte[] o = null, have;
                    if (a != null) a.Rows.TryGetValue(r.Id, out o);
                    if (r.Kind == 'M')
                    {
                        if (own.Rows.ContainsKey(r.Id)) { bad.Add(-r.Id); continue; }       // moved by an earlier run
                    }
                    else if ((r.Kind == 'N' || r.Kind == 'O') && own.Rows.TryGetValue(r.Id, out have) && !(R.Moves.ContainsKey(r.Id) && !own.Rows.ContainsKey(R.Moves[r.Id])))
                    {
                        if (Crc.Of(have) != r.New) { byte[] w = Recipe.Build(r, own, o, true); if (w == null || !w.SequenceEqual(have)) bad.Add(r.Id); }
                        else bad.Add(-r.Id);                                                // already there
                        continue;
                    }
                    var b = Recipe.Build(r, own, o, r.Kind != 'U' || o != null);
                    if (b == null) { bad.Add(r.Kind == 'M' ? -r.Id : r.Id); continue; }
                    if (Crc.Of(b) != r.New) Interlocked.Increment(ref newer);
                    done[r.Id] = b;
                }
                var baseMoves = g.Where(r => r.Kind == 'M' && done.ContainsKey(r.Id)).ToList();
                foreach (var r in baseMoves) own.Rows.Remove(r.Moved);
                foreach (var kv in done) own.Rows[kv.Key] = kv.Value;
                lock (skipped)
                {
                    foreach (var i in bad) skipped.Add(t.Name + ":" + Math.Abs(i));
                    newTables[t.Name] = own;
                    var f = Work("data\\" + t.Name);
                    File.WriteAllBytes(f, own.Save());
                    put[DataFile(t.Name)] = f;
                    int changed = bad.Count(i => i > 0);
                    if (changed > 0) Note(T.F("c.n.changed", t.Name, changed, string.Join(", ", bad.Where(i => i > 0).Take(5))));
                }
            });
            if (newer > 0) Note(T.F("c.n.newer", newer));
        }

        // ------------------------------------------------------------------ texts

        static readonly byte[] Zero4 = new byte[4];

        static List<KeyValuePair<string, byte[]>> ReadStrings(byte[] d, string name, Dictionary<string, int> index)
        {
            var r = new List<KeyValuePair<string, byte[]>>();
            int p = 0;
            while (p + 68 <= d.Length)
            {
                int n = BitConverter.ToInt32(d, p + 64);
                if (n < 0 || p + 68 + n > d.Length) throw new StepFailed(T.F("c.e.format", name));
                int e = p;
                while (e < p + 64 && d[e] != 0) e++;
                var rec = new byte[68 + n];
                Buffer.BlockCopy(d, p, rec, 0, rec.Length);
                var k = Official.Latin.GetString(d, p, e - p).ToLowerInvariant();
                if (!index.ContainsKey(k)) { index[k] = r.Count; r.Add(new KeyValuePair<string, byte[]>(k, rec)); }
                p += 68 + n;
            }
            if (p != d.Length) throw new StepFailed(T.F("c.e.format", name));
            return r;
        }

        static readonly Regex SysKey = new Regex(@"^sys(\d+)_", RegexOptions.IgnoreCase | RegexOptions.Compiled);
        static readonly Regex SixDigits = new Regex(@"(?<!\d)\d{6}(?!\d)", RegexOptions.Compiled);

        static byte[] Rec(string key, byte[] text)
        {
            var r = new byte[68 + text.Length];
            Official.Latin.GetBytes(key, 0, Math.Min(63, key.Length), r, 0);
            Buffer.BlockCopy(BitConverter.GetBytes(text.Length), 0, r, 64, 4);
            Buffer.BlockCopy(text, 0, r, 68, text.Length);
            return r;
        }

        static string TextOf(byte[] rec)
        {
            int e = 68;
            while (e < rec.Length && rec[e] != 0) e++;
            return Encoding.UTF8.GetString(rec, 68, e - 68);
        }

        void Texts(HashSet<string> u, bool official, HashSet<Recipe.Row> rows, HashSet<string> skipped, Dictionary<string, string> put, Dictionary<string, Dictionary<string, string>> sql)
        {
            var ownTexts = R.OwnTexts.Where(t => u.Contains(t[0])).ToList();
            if (!official && ownTexts.Count == 0) return;
            var ids = new HashSet<int>(rows.Where(r => r.Kind == 'N' && !skipped.Contains(r.Key)).Select(r => r.Id));
            var fresh = new HashSet<int>(R.Tables.Values.SelectMany(t => t.Rows).Where(r => r.Kind == 'N').Select(r => r.Id));
            bool update = u.Contains("upd_text");
            var langs = Directory.GetFiles(Path.Combine(Game, @"Resource\data"), "string_*.db").Select(f => Path.GetFileNameWithoutExtension(f).Substring(7).ToLowerInvariant()).ToList();
            var moved = new HashSet<int>(rows.Where(r => r.Kind == 'M' && !skipped.Contains(r.Key)).Select(r => r.Moved));
            Func<string, string> renumber = s => SixDigits.Replace(s, m => { int n; return R.Moves.TryGetValue(int.Parse(m.Value), out n) ? n.ToString() : m.Value; });
            int kept = 0;
            Official.Run(langs, l =>
            {
                Cancel.ThrowIfCancellationRequested();
                var f = DataFile("string_" + l + ".db");
                var ix = new Dictionary<string, int>();
                var own = ReadStrings(File.ReadAllBytes(f), f, ix);
                var list = own.ToList();
                var changes = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
                Action<string, byte[]> set = (k, rec) =>
                {
                    int i;
                    if (ix.TryGetValue(k, out i)) list[i] = new KeyValuePair<string, byte[]>(k, rec);
                    else { ix[k] = list.Count; list.Add(new KeyValuePair<string, byte[]>(k, rec)); }
                    changes[Official.Latin.GetString(rec, 0, 64).Split('\0')[0]] = TextOf(rec);      // the key as it is written in the game
                };
                List<Recipe.Text> want;
                var gone = new HashSet<string>();
                if (official && R.Texts.TryGetValue(l, out want))
                {
                    var ax = new Dictionary<string, int>();
                    var a = ReadStrings(off.Data("data\\string_" + l + ".db"), l, ax);
                    // our own objects take their texts along
                    var src = new Dictionary<string, byte[]>();
                    foreach (var kv in own) { var m = SysKey.Match(kv.Key); if (m.Success && moved.Contains(int.Parse(m.Groups[1].Value))) { src[kv.Key] = kv.Value; gone.Add(kv.Key); } }
                    foreach (var kv in src)
                    {
                        var nk = SysKey.Replace(kv.Key, m => "Sys" + R.Moves[int.Parse(m.Groups[1].Value)] + "_");
                        var rec = kv.Value.Skip(68).ToArray();
                        if (rec.Length == 0 || rec[0] == 0) continue;            // no text in this language
                        set(nk.ToLowerInvariant(), Rec(nk, Official.Latin.GetBytes(renumber(Official.Latin.GetString(rec)))));
                    }
                    foreach (var t in want)
                    {
                        int i, o;
                        if (t.From != null || !ax.TryGetValue(t.Key, out i)) continue;
                        var m = SysKey.Match(t.Key);
                        int id = m.Success ? int.Parse(m.Groups[1].Value) : 0;
                        bool freed = moved.Contains(id);
                        if (freed || (id != 0 && fresh.Contains(id))) { if (!freed && !ids.Contains(id)) continue; }
                        else if (t.Exists && !update) continue;
                        if (!freed && ix.TryGetValue(t.Key, out o))
                        {
                            if (list[o].Value.Skip(68).SequenceEqual(a[i].Value.Skip(68))) continue;
                            if (!t.Exists || Crc.Of(list[o].Value, 68, list[o].Value.Length - 68) != t.Old) { Interlocked.Increment(ref kept); continue; }
                            var keep = (byte[])a[i].Value.Clone();
                            Buffer.BlockCopy(list[o].Value, 0, keep, 0, 64);        // the key as we write it
                            set(t.Key, keep);
                        }
                        else set(t.Key, a[i].Value);
                        gone.Remove(t.Key);
                    }
                }
                foreach (var t in ownTexts) if (!ix.ContainsKey(t[1].ToLowerInvariant())) set(t[1].ToLowerInvariant(), Rec(t[1], Encoding.UTF8.GetBytes(t[2] + "\0")));
                if (changes.Count == 0) return;
                var o2 = Work("data\\string_" + l + ".db");
                using (var s = new FileStream(o2, FileMode.Create, FileAccess.Write, FileShare.None, 1 << 20))
                    foreach (var kv in list) if (!gone.Contains(kv.Key)) s.Write(kv.Value, 0, kv.Value.Length);
                lock (sql) { sql[l] = changes; put[f] = o2; }
            });
            if (kept > 0) Note(T.F("c.n.texts", kept));
            if (official) LuaTexts(put);
        }

        /// <summary>string_xx.lua: the official file plus our keys that it does not have.</summary>
        void LuaTexts(Dictionary<string, string> put)
        {
            var rx = new Regex(@"^\s*(?:\[\s*""([^""]+)""\s*\]|([A-Za-z_]\w*))\s*=");
            foreach (var n in new[] { "string_de.lua", "string_eneu.lua", "loginstring_de.lua", "loginstring_eneu.lua" })
            {
                var f = DataFile(n);
                if (!File.Exists(f)) continue;
                var a = Official.Latin.GetString(off.Data("data\\" + n));
                Func<string, string> key = l => { var m = rx.Match(l); return !m.Success ? null : m.Groups[1].Success ? m.Groups[1].Value : m.Groups[2].Value; };
                var have = new HashSet<string>(a.Replace("\r", "").Split('\n').Select(key).Where(k => k != null));
                var miss = Official.Latin.GetString(File.ReadAllBytes(f)).Replace("\r", "").Split('\n').Where(l => { var k = key(l); return k != null && !have.Contains(k); }).ToList();
                if (miss.Any(l => l.TrimEnd().EndsWith(","))) { Note(n + ": " + T.Get("c.n.kept")); continue; }
                var o = Work("data\\" + n);
                File.WriteAllBytes(o, Official.Latin.GetBytes(a.TrimEnd() + "\r\n" + string.Concat(miss.Select(l => l + "\r\n"))));
                put[f] = o;
            }
        }

        // ------------------------------------------------------------------ files, maps and images

        void Files(HashSet<string> u, Dictionary<string, string> put)
        {
            var maps = new HashSet<string>(R.Zones.Where(z => u.Contains("z" + z.Id)).SelectMany(z => z.Maps), StringComparer.OrdinalIgnoreCase);
            var zoneMaps = new HashSet<string>(R.Zones.SelectMany(z => z.Maps), StringComparer.OrdinalIgnoreCase);
            var want = R.Files.Where(f => f.Group == "base" || u.Contains(f.Group) || (f.Group == "wdb" && (maps.Contains(f.Path) || (u.Contains("upd_zone") && !zoneMaps.Contains(f.Path))))).ToList();
            var missing = new List<string>();
            int newer = 0, kept = 0, count = 0;
            long start = off.BytesRead;
            var todo = new List<Recipe.FileDef>();
            foreach (var f in want)
            {
                if (f.Image) continue;
                var t = Path.Combine(Game, "Resource", f.Path.Replace('/', '\\'));
                if (File.Exists(t))
                {
                    uint c = Crc.Of(File.ReadAllBytes(t));
                    if (c == f.Crc) continue;
                    if (f.Old == 0 || c != f.Old) { kept++; continue; }
                }
                todo.Add(f);
            }
            var images = want.Where(f => f.Image).ToList();
            if (images.Count > 0)
            {
                var have = OwnIndex();
                images = images.Where(f =>
                {
                    if (!f.Loose) return !have.Names.ContainsKey(f.Path);
                    var t = Path.Combine(Game, "Resource", f.Path);
                    if (!File.Exists(t)) return true;
                    if (Crc.Of(File.ReadAllBytes(t)) == f.Old) return true;
                    return false;
                }).ToList();
            }
            int total = todo.Count + images.Count;
            Action one = () =>
            {
                int k = Interlocked.Increment(ref count);
                if (k % 50 == 0 || k == total) Activity(T.F("c.a.filesp", k, total, ((off.BytesRead - start) >> 20)), 0.25 + 0.5 * k / Math.Max(1, total));
            };
            Action<Recipe.FileDef, byte[]> store = (f, d) =>
            {
                if (d.Length != f.Size || Crc.Of(d) != f.Crc) Interlocked.Increment(ref newer);
                var o = Work(f.Path.Replace('/', '\\'));
                File.WriteAllBytes(o, d);
                lock (put) put[Path.Combine(Game, "Resource", f.Path.Replace('/', '\\'))] = o;
                one();
            };
            foreach (var g in todo.Where(f => f.Source != "wdb").GroupBy(f => f.Source))
            {
                var by = g.ToDictionary(f => f.Path.Replace('/', '\\'), StringComparer.OrdinalIgnoreCase);
                off.ForEach(g.Key, by.Keys, (n, d) => store(by[n], new Official.Rec(d).Body()), null, missing);
            }
            foreach (var f in todo.Where(f => f.Source == "wdb"))
            {
                var n = f.Path.Replace('/', '\\');
                if (!off.Has(n)) { missing.Add(n); continue; }
                Activity(T.F("c.a.map", Path.GetFileName(n), f.Size >> 20), -1);
                store(f, off.Whole(n));
            }
            if (images.Count > 0) Images(images, put, missing, one, ref newer);
            if (kept > 0) Note(T.F("c.n.files", kept));
            if (newer > 0) Note(T.F("c.n.newerfiles", newer));
            if (missing.Count > 0) Note(T.F("c.n.missing", missing.Count, string.Join(", ", missing.Take(3))));
            Log("Files: " + todo.Count + ", images: " + images.Count + ", read " + ((off.BytesRead - start) >> 20) + " MB");
        }

        string ImageArchive { get { return Path.Combine(Game, @"Resource\fdb\other.fdb"); } }

        Official.Archive OwnIndex()
        {
            using (var fs = File.OpenRead(ImageArchive))
                return Official.ReadIndex("other.fdb", fs.Length, (a, b) => { var d = new byte[b - a]; fs.Position = a; int n = 0, k; while (n < d.Length && (k = fs.Read(d, n, d.Length - n)) > 0) n += k; return d; });
        }

        /// <summary>
        /// New images go into the archive other.fdb. The official game packs many of them with "Redux", which our client cannot
        /// read: those are unpacked with the official game's own redux_runtime.dll (32 bit, therefore a helper program).
        /// </summary>
        void Images(List<Recipe.FileDef> images, Dictionary<string, string> put, List<string> missing, Action one, ref int newerCount)
        {
            var host = Path.Combine(work, "host");
            Directory.CreateDirectory(host);
            using (var s = typeof(ContentEngine).Assembly.GetManifestResourceStream("imagehost.exe")) using (var d = File.Create(Path.Combine(host, "imagehost.exe"))) s.CopyTo(d);
            foreach (var f in new[] { "redux_runtime.dll", "redux_nvtt.dll", @"Microsoft.VC80.CRT\Microsoft.VC80.CRT.manifest", @"Microsoft.VC80.CRT\msvcr80.dll", @"Microsoft.VC80.CRT\msvcp80.dll", @"Microsoft.VC80.CRT\msvcm80.dll" })
            {
                var t = Path.Combine(host, f);
                Directory.CreateDirectory(Path.GetDirectoryName(t));
                File.WriteAllBytes(t, off.Whole(f));
            }
            var by = images.ToDictionary(f => f.Path, StringComparer.OrdinalIgnoreCase);
            var parts = new List<KeyValuePair<string, KeyValuePair<string, Official.Pos>>>();       // name -> (part file, position)
            int part = 0, newer = 0;
            Action<List<byte[]>> finish = recs =>
            {
                var made = Convert(recs, host);
                var pf = Path.Combine(work, "img" + Interlocked.Increment(ref part) + ".bin");
                using (var o = File.Create(pf))
                    foreach (var m in made)
                    {
                        var rec = new Official.Rec(m);
                        var def = by[rec.Name];
                        var body = rec.Body();
                        if (def.Loose)
                        {
                            var lf = Work(def.Path);
                            File.WriteAllBytes(lf, Dds(BitConverter.ToInt32(m, rec.Data), BitConverter.ToInt32(m, rec.Data + 4), BitConverter.ToInt32(m, rec.Data + 8), BitConverter.ToInt32(m, rec.Data + 12), body));
                            lock (put) put[Path.Combine(Game, "Resource", def.Path)] = lf;
                            one();
                            continue;
                        }
                        if (body.Length != def.Size || Crc.Of(body) != def.Crc) Interlocked.Increment(ref newer);
                        lock (parts) parts.Add(new KeyValuePair<string, KeyValuePair<string, Official.Pos>>(rec.Name, new KeyValuePair<string, Official.Pos>(pf, new Official.Pos { Off = o.Position, Len = m.Length })));
                        o.Write(m, 0, m.Length);
                        one();
                    }
            };
            foreach (var g in images.GroupBy(f => f.Source))
            {
                var box = new List<byte[]>();
                long size = 0;
                off.ForEach(g.Key, g.Select(f => f.Path), (n, d) =>
                {
                    List<byte[]> full = null;
                    lock (box) { box.Add(d); size += d.Length; if (size > 16 << 20 || box.Count >= 200) { full = box.ToList(); box.Clear(); size = 0; } }
                    if (full != null) finish(full);
                }, null, missing);
                if (box.Count > 0) finish(box);
            }
            newerCount += newer;
            if (parts.Count == 0) return;

            // the archive again: our entries as they are, the new ones added, names in order
            var have = OwnIndex();
            var all = have.Names.Select(k => new KeyValuePair<string, KeyValuePair<string, Official.Pos>>(k.Key, new KeyValuePair<string, Official.Pos>(ImageArchive, k.Value)))
                .Concat(parts).OrderBy(k => k.Key, StringComparer.Ordinal).ToList();
            var names = all.Select(k => Official.Latin.GetBytes(k.Key)).ToList();
            var streams = all.Select(k => k.Value.Key).Distinct().ToDictionary(f => f, f => File.OpenRead(f));
            var outFile = Work("fdb\\other.fdb");
            try
            {
                using (var o = new FileStream(outFile, FileMode.Create, FileAccess.ReadWrite, FileShare.None, 1 << 20))
                {
                    long at = 12 + 20L * all.Count + names.Sum(n => n.Length + 1);
                    var heads = new List<byte[]>();
                    foreach (var k in all)
                    {
                        var s = streams[k.Value.Key];
                        var h = new byte[32];
                        s.Position = k.Value.Value.Off;
                        s.Read(h, 0, 32);
                        heads.Add(h);
                    }
                    Action<byte[]> w = b => o.Write(b, 0, b.Length);
                    w(BitConverter.GetBytes(0x46444201)); w(BitConverter.GetBytes(all.Count));
                    for (int i = 0; i < all.Count; i++)
                    {
                        w(heads[i].Skip(4).Take(4).ToArray()); w(heads[i].Skip(20).Take(8).ToArray()); w(BitConverter.GetBytes((uint)at));
                        at += BitConverter.ToUInt32(heads[i], 0);
                    }
                    if (at >= 1L << 31) throw new StepFailed(T.F("c.e.format", "other.fdb > 2 GB"));
                    foreach (var n in names) w(BitConverter.GetBytes(n.Length));
                    w(BitConverter.GetBytes(names.Sum(n => n.Length + 1)));
                    foreach (var n in names) { w(n); o.WriteByte(0); }
                    var buf = new byte[1 << 20];
                    for (int i = 0; i < all.Count; i++)
                    {
                        var s = streams[all[i].Value.Key];
                        s.Position = all[i].Value.Value.Off;
                        long left = BitConverter.ToUInt32(heads[i], 0);
                        while (left > 0) { int n = s.Read(buf, 0, (int)Math.Min(left, buf.Length)); if (n <= 0) throw new EndOfStreamException(all[i].Key); o.Write(buf, 0, n); left -= n; }
                    }
                }
            }
            finally { foreach (var s in streams.Values) s.Dispose(); }
            put[ImageArchive] = outFile;
        }

        /// <summary>A picture file for the loose folders: 32 bit (4), DXT1 (5) or DXT5 (8).</summary>
        static byte[] Dds(int format, int width, int height, int levels, byte[] data)
        {
            if (format != 4 && format != 5 && format != 8) throw new StepFailed(T.F("c.e.format", "dds " + format));
            var d = new byte[128 + data.Length];
            Action<int, int> w = (at, v) => BitConverter.GetBytes(v).CopyTo(d, at);
            w(0, 0x20534444); w(4, 124); w(8, levels > 1 ? 0xA1007 : 0x81007); w(12, height); w(16, width);
            w(20, Math.Max(1, (width + 3) / 4) * Math.Max(1, (height + 3) / 4) * (format == 5 ? 8 : 16)); w(28, levels);
            if (format == 4)
            {
                Array.Resize(ref d, 128 + width * height * 4);
                w(8, 0x81007); w(20, width * height * 4); w(76, 32); w(80, 0x41); w(88, 32); w(92, 0xFF0000); w(96, 0xFF00); w(100, 0xFF); w(104, unchecked((int)0xFF000000)); w(108, 0x1000);
                Buffer.BlockCopy(data, 0, d, 128, width * height * 4);
                return d;
            }
            w(76, 32); w(80, 4); w(84, format == 5 ? 0x31545844 : 0x35545844); w(108, levels > 1 ? 0x401008 : 0x1000);
            data.CopyTo(d, 128);
            return d;
        }

        static byte[] Block(IEnumerable<byte[]> d)
        {
            var m = new MemoryStream();
            var l = d.ToList();
            m.Write(BitConverter.GetBytes(l.Count), 0, 4);
            foreach (var x in l) { m.Write(BitConverter.GetBytes(x.Length), 0, 4); m.Write(x, 0, x.Length); }
            return m.ToArray();
        }

        byte[] Host(string host, string mode, byte[] input)
        {
            var id = Guid.NewGuid().ToString("N");
            string i = Path.Combine(host, id + ".in"), o = Path.Combine(host, id + ".out");
            File.WriteAllBytes(i, input);
            using (var p = Process.Start(new ProcessStartInfo(Path.Combine(host, "imagehost.exe"), mode + id + ".in " + id + ".out") { WorkingDirectory = host, CreateNoWindow = true, UseShellExecute = false }))
            {
                if (!p.WaitForExit(300000)) { p.Kill(); throw new StepFailed("imagehost: timeout"); }
                if (p.ExitCode != 0) throw new StepFailed("imagehost: " + p.ExitCode);
            }
            var r = File.ReadAllBytes(o);
            File.Delete(i); File.Delete(o);
            return r;
        }

        /// <summary>Image records the way our client reads them: header (format, width, height, levels) and zlib data.</summary>
        List<byte[]> Convert(List<byte[]> recs, string host)
        {
            var res = new List<byte[]>();
            var redux = new List<Official.Rec>();
            var plain = new List<Official.Rec>();       // not packed at all: only packed the usual way
            foreach (var d in recs)
            {
                var r = new Official.Rec(d);
                if (r.Type != 1 && r.Pack == 4) { redux.Add(r); continue; }
                if (r.Type != 1 && r.Pack == 0) { plain.Add(r); continue; }
                var c = d.Take(r.Size).ToArray();
                if (r.Type != 1 && BitConverter.ToInt32(c, r.Data) == 6) c[r.Data] = 5;
                res.Add(c);
            }
            if (redux.Count == 0 && plain.Count == 0) return res;
            int p = 0;
            var raw = new List<byte[]>();
            var heads = new List<int[]>();
            var x = redux.Count == 0 ? null : Host(host, "", Block(redux.Select(r => r.D.Skip(r.Data + 16).Take(r.Packed).ToArray())));
            foreach (var r in redux)
            {
                int code = BitConverter.ToInt32(x, p), levels = BitConverter.ToInt32(x, p + 4);
                int pf = (BitConverter.ToInt32(x, p + 24) >> 8) & 255;
                p += 76;
                var m = new MemoryStream();
                for (int k = 0; k < levels; k++) { int n = BitConverter.ToInt32(x, p + 48); p += 52; m.Write(x, p, n); p += n; }
                if (code != 0 || (pf != 1 && pf != 17 && pf != 21)) throw new StepFailed(T.F("c.e.format", r.Name));
                var h = Enumerable.Range(0, 4).Select(k => BitConverter.ToInt32(r.D, r.Data + 4 * k)).ToArray();
                int fmt = pf == 1 || pf == 21 ? 5 : (h[0] == 5 || h[0] == 6) ? 8 : h[0];
                Func<int, int> need = lv => { int w = h[1], g = h[2], s = 0; for (int k = 0; k < lv; k++) { s += Math.Max(1, (w + 3) / 4) * Math.Max(1, (g + 3) / 4) * (fmt == 5 ? 8 : 16); w = Math.Max(1, w / 2); g = Math.Max(1, g / 2); } return s; };
                if (m.Length < need(h[3])) h[3] = levels;
                if (m.Length < need(h[3])) throw new StepFailed(T.F("c.e.format", r.Name));
                h[0] = fmt;
                heads.Add(h);
                raw.Add(m.ToArray().Take(need(h[3])).ToArray());
            }
            foreach (var r in plain)
            {
                var h = Enumerable.Range(0, 4).Select(k => BitConverter.ToInt32(r.D, r.Data + 4 * k)).ToArray();
                if (h[0] == 6) h[0] = 5;
                heads.Add(h);
                raw.Add(r.Body());
            }
            redux.AddRange(plain);
            var z = Host(host, "z ", Block(raw));
            p = 0;
            for (int i = 0; i < redux.Count; i++)
            {
                var r = redux[i];
                int n = BitConverter.ToInt32(z, p);
                p += 4;
                var o = new MemoryStream();
                foreach (var v in new[] { r.Data + 16 + n, 2, 3, raw[i].Length, n }) o.Write(BitConverter.GetBytes(v), 0, 4);
                o.Write(r.D, 20, r.Data - 20);
                foreach (var v in heads[i]) o.Write(BitConverter.GetBytes(v), 0, 4);
                o.Write(z, p, n);
                p += n;
                res.Add(o.ToArray());
            }
            return res;
        }

        // ------------------------------------------------------------------ zones and our own files

        void Zones(HashSet<string> u, Dictionary<string, string> put)
        {
            var zones = R.Zones.Where(z => u.Contains(z.Own ? "own_zones" : "z" + z.Id)).ToList();
            if (zones.Count == 0) return;
            foreach (var z in zones)
            {
                var t = Path.Combine(Game, "Server", "Zone_" + z.Id + ".ini");
                if (File.Exists(t)) continue;
                var o = Work("ini\\Zone_" + z.Id + ".ini");
                File.WriteAllBytes(o, z.Ini);
                put[t] = o;
            }
            var x = Path.Combine(Game, @"RA Server Controller\RAServerController.xml");
            if (!File.Exists(x)) { Note(T.F("c.n.noxml", x)); return; }
            var d = File.ReadAllBytes(x);
            bool bom = d.Length > 3 && d[0] == 0xEF && d[1] == 0xBB;
            var s = Encoding.UTF8.GetString(d, bom ? 3 : 0, d.Length - (bom ? 3 : 0));
            var nl = s.Contains("\r\n") ? "\r\n" : "\n";
            var like = Regex.Match(s, @"<Member Name=""RegionName"">([^<]*)</Member>\s*<Member Name=""GroupName"">[^<]*</Member>\s*<Member Name=""ServerName"">ZONE_1 [^<]*</Member>\s*<Member Name=""ExePath"">([^<]*)</Member>");
            if (!like.Success) { Note(T.F("c.n.noxml", x)); return; }
            var add = new StringBuilder();
            foreach (var z in zones)
            {
                var m = Regex.Match(s, @"(<Member Name=""ServerName"">ZONE_" + z.Id + @" [^<]*</Member>\s*<Member Name=""ExePath"">[^<]*</Member>\s*<Member Name=""CmdLine"">)([^<]*)(</Member>)");
                if (m.Success)
                {
                    if (!m.Groups[2].Value.Equals("Zone_" + z.Id + ".INI", StringComparison.OrdinalIgnoreCase)) s = s.Remove(m.Groups[2].Index, m.Groups[2].Length).Insert(m.Groups[2].Index, "Zone_" + z.Id + ".INI");
                    if (z.Own) s = Regex.Replace(s, @"(<Member Name=""ServerName"">)ZONE_" + z.Id + @" [^<]*(</Member>)", k => k.Groups[1].Value + "ZONE_" + z.Id + " [" + z.Name + "]" + k.Groups[2].Value);
                    continue;
                }
                add.Append(nl + "        <Class Type=\"ServerXML\" Version=\"1.0\">" + nl);
                foreach (var v in new[] { new[] { "RegionName", like.Groups[1].Value }, new[] { "GroupName", z.Section }, new[] { "ServerName", "ZONE_" + z.Id + " [" + z.Name + "]" }, new[] { "ExePath", like.Groups[2].Value }, new[] { "CmdLine", "Zone_" + z.Id + ".INI" }, new[] { "Disabled", "false" } })
                    add.Append("            <Member Name=\"" + v[0] + "\">" + v[1] + "</Member>" + nl);
                add.Append("        </Class>" + nl);
            }
            int at = s.LastIndexOf("    </Collection>", StringComparison.Ordinal);
            if (at < 0) { Note(T.F("c.n.noxml", x)); return; }
            s = s.Insert(at, add.ToString());
            System.Xml.Linq.XDocument.Parse(s);
            var w = Work("RAServerController.xml");
            File.WriteAllBytes(w, (bom ? new byte[] { 0xEF, 0xBB, 0xBF } : new byte[0]).Concat(Encoding.UTF8.GetBytes(s)).ToArray());
            put[x] = w;
        }

        void OwnFiles(HashSet<string> u, bool official, Dictionary<string, string> put)
        {
            bool dev = Dev != null && Directory.Exists(Path.Combine(Dev, "SourceCodeVS2019"));
            var f = R.Own.Where(x => (x.Unit == "base" ? official : u.Contains(x.Unit)) && (x.Root == "game" || dev)).ToList();
            if (!dev && u.Contains("own_src")) Note(T.F("c.n.nodev", Dev));
            R.UnpackOwn(f, x => { var o = Path.Combine(work, "own", x.Root, x.Path.Replace('/', '\\')); put[Path.Combine(x.Root == "game" ? Game : Dev, x.Path.Replace('/', '\\'))] = o; return o; });
        }

        // ------------------------------------------------------------------ write: backup, database, files

        void Commit(HashSet<string> u, bool official, HashSet<Recipe.Row> rows, HashSet<string> skipped, Dictionary<string, Dictionary<string, string>> texts, Dictionary<string, string> put)
        {
            Say(T.Get("c.a.backup"), 0.76);
            var list = new List<string>();
            var old = Path.Combine(run, "old");
            foreach (var t in put.Keys)
            {
                if (File.Exists(t))
                {
                    var b = Path.Combine(old, list.Count.ToString());
                    Directory.CreateDirectory(old);
                    File.Copy(t, b);
                    list.Add("old|" + list.Count + "|" + t);
                }
                else list.Add("new||" + t);
            }
            list.Add("sql|" + (NoSql ? "" : Path.GetFileName(run)) + "|" + Database + "|" + GlobalDb);
            File.WriteAllLines(Path.Combine(run, "files.txt"), list, new UTF8Encoding(false));
            if (!NoSql)
            {
                Say(T.Get("c.a.sql"), 0.78);
                SqlChanges(u, official, rows, skipped, texts);
            }
            Say(T.F("c.a.write", put.Count), 0.96);
            try
            {
                foreach (var kv in put)
                {
                    Directory.CreateDirectory(Path.GetDirectoryName(kv.Key));
                    if (File.Exists(kv.Key)) File.SetAttributes(kv.Key, FileAttributes.Normal);
                    File.Copy(kv.Value, kv.Key, true);
                    if (new FileInfo(kv.Key).Length != new FileInfo(kv.Value).Length) throw new IOException(kv.Key);
                }
                if (tx != null) { tx.Commit(); tx = null; }
            }
            catch
            {
                Restore(list, run);
                File.Move(Path.Combine(run, "files.txt"), Path.Combine(run, "failed.txt"));
                throw;
            }
        }

        static void Restore(IEnumerable<string> list, string run)
        {
            foreach (var l in list)
            {
                var p = l.Split(new[] { '|' }, 3);
                if (p[0] == "old") File.Copy(Path.Combine(run, "old", p[1]), p[2], true);
                else if (p[0] == "new" && File.Exists(p[2])) File.Delete(p[2]);
            }
        }

        // ------------------------------------------------------------------ undo

        public static string LastRun(string game)
        {
            var d = Path.Combine(game, Folder);
            return !Directory.Exists(d) ? null : Directory.GetDirectories(d).Where(x => File.Exists(Path.Combine(x, "files.txt"))).OrderBy(x => x).LastOrDefault();
        }

        /// <summary>Takes back the last installation: files and database rows.</summary>
        public void Undo()
        {
            CheckFree();
            run = LastRun(Game);
            if (run == null) throw new StepFailed(T.Get("c.e.noundo"));
            Say(T.F("c.a.undo", Path.GetFileName(run)), 0.1);
            var list = File.ReadAllLines(Path.Combine(run, "files.txt"));
            var sql = list.Select(l => l.Split('|')).First(p => p[0] == "sql");
            try
            {
                if (sql[1] != "" && !NoSql)
                {
                    Database = sql[2]; GlobalDb = sql[3];
                    Connect();
                    tx = con.BeginTransaction();
                    Exec("SET XACT_ABORT ON");
                    SqlUndo(sql[1]);
                }
                Activity(T.Get("c.a.undofiles"), 0.7);
                Restore(list, run);
                if (tx != null) { tx.Commit(); tx = null; }
            }
            catch { try { if (tx != null) tx.Rollback(); } catch { } throw; }
            finally { tx = null; if (con != null) { con.Dispose(); con = null; } }
            File.Move(Path.Combine(run, "files.txt"), Path.Combine(run, "undone.txt"));
            var f = Path.Combine(Game, Folder, "installed.txt");
            if (File.Exists(f)) File.Delete(f);
            Activity(T.Get("c.a.done"), 1);
            Log("Undone: " + run);
        }

        // ------------------------------------------------------------------ database

        void Connect()
        {
            var srv = SqlServer;
            if (string.IsNullOrEmpty(srv))
            {
                var l = File.ReadAllLines(Path.Combine(Game, @"Server\Global.ini"), Win).FirstOrDefault(x => Regex.IsMatch(x, @"^\s*Game_DBServer\s*="));
                srv = l == null ? "127.0.0.1,1433" : Regex.Split(l, "=")[1].Trim();
                srv = Regex.Replace(srv, @"^([^\\,]+)\\[^,]+,", "$1,");      // "address\instance,port" -> "address,port"
            }
            con = new SqlConnection("Server=" + srv + ";Database=" + Database + (string.IsNullOrEmpty(SqlUser) ? ";Integrated Security=SSPI" : "") + ";Connect Timeout=8");
            if (!string.IsNullOrEmpty(SqlUser)) { var b = new SqlConnectionStringBuilder(con.ConnectionString) { UserID = SqlUser, Password = SqlPassword }; con.ConnectionString = b.ConnectionString; }
            try { con.Open(); }
            catch (Exception ex) { con = null; throw new StepFailed(T.F("c.e.sql", srv, ex.Message)); }
        }

        SqlCommand Cmd(string s) { return new SqlCommand(s, con, tx) { CommandTimeout = 900 }; }
        int Exec(string s) { using (var c = Cmd(s)) return c.ExecuteNonQuery(); }
        object Scalar(string s) { using (var c = Cmd(s)) return c.ExecuteScalar(); }
        DataTable Query(string s) { var t = new DataTable(); using (var c = Cmd(s)) using (var a = new SqlDataAdapter(c)) a.Fill(t); return t; }
        void Bulk(DataTable t, string name)
        {
            using (var b = new SqlBulkCopy(con, SqlBulkCopyOptions.KeepNulls, tx) { DestinationTableName = name, BulkCopyTimeout = 900, BatchSize = 5000 })
            {
                foreach (DataColumn c in t.Columns) b.ColumnMappings.Add(c.ColumnName, c.ColumnName);
                b.WriteToServer(t);
            }
        }

        string undoName;                         // rd_undo.[<run>_...]
        string Undone(string what) { return "rd_undo.[" + undoName + "_" + what + "]"; }

        string Columns(string table, string prefix = "")
        {
            return string.Join(",", Query("SELECT name FROM sys.columns WHERE object_id=OBJECT_ID('dbo." + table + "') AND is_computed=0 ORDER BY column_id").Rows.Cast<DataRow>().Select(r => prefix + "[" + r[0] + "]"));
        }

        /// <summary>Copies the rows as they are now into an undo table (UNION ALL drops the identity property).</summary>
        void Keep(string table, string join, string what)
        {
            var c = Columns(table, "d.");
            Exec("SELECT " + c + " INTO " + Undone(what) + " FROM dbo.[" + table + "] d JOIN " + join + " UNION ALL SELECT TOP 0 " + c + " FROM dbo.[" + table + "] d");
        }

        void SqlChanges(HashSet<string> u, bool official, HashSet<Recipe.Row> rows, HashSet<string> skipped, Dictionary<string, Dictionary<string, string>> texts)
        {
            undoName = Path.GetFileName(run);
            tx = con.BeginTransaction();
            Exec("SET XACT_ABORT ON");
            Exec("IF SCHEMA_ID('rd_undo') IS NULL EXEC('CREATE SCHEMA rd_undo')");
            Exec("CREATE TABLE " + Undone("new") + "(tab varchar(64) NOT NULL, id varchar(64) NOT NULL)");
            Exec("CREATE TABLE " + Undone("same") + "(tab varchar(64) NOT NULL)");
            var chosen = new HashSet<string>(rows.Where(r => !skipped.Contains(r.Key)).Select(r => r.Key), StringComparer.OrdinalIgnoreCase);
            int n = 0;
            foreach (var s in R.Sql)
            {
                Table t;
                if (!newTables.TryGetValue(s.Table, out t)) continue;
                var def = R.Tables[s.Table];
                Cancel.ThrowIfCancellationRequested();
                Activity(T.F("c.a.sqlp", s.Name), 0.78 + 0.1 * n++ / R.Sql.Count);
                var updGroup = def.Rows.Where(r => r.Kind == 'U').Select(r => UnitOf(r.Group)).FirstOrDefault(g => g.StartsWith("upd_"));
                var todo = s.Rows.Where(r =>
                {
                    int id = r.Id + s.Shift;
                    return def.ById.ContainsKey(id) ? chosen.Contains(s.Table + ":" + id) : official && updGroup != null && u.Contains(updGroup) && t.Rows.ContainsKey(id);
                }).ToList();
                if (todo.Count > 0) SqlTable(s, todo, t);
            }
            Activity(T.Get("c.a.sqltexts"), 0.88);
            SqlTexts(official, rows, skipped, texts);
            if (official) Spawned();
            foreach (var sp in R.Spawns.Where(x => u.Contains(x[0])).GroupBy(x => x[0] + "/" + x[1])) Spawn(sp.ToList());
        }

        readonly List<int> newIds = new List<int>();        // objects that are new in the database: each needs a name row

        void SqlTable(Recipe.SqlTable s, List<Recipe.SqlRow> todo, Table t)
        {
            var key = s.Cols[0].Name;
            var ids = new DataTable();
            ids.Columns.Add("id", typeof(int));
            foreach (var r in todo) ids.Rows.Add(r.Id);
            Exec("CREATE TABLE #k(id int NOT NULL PRIMARY KEY)");
            Bulk(ids, "#k");
            var cols = s.Cols.Select(c => c.Name).ToList();
            var list = string.Join(",", cols.Select(c => "d.[" + c + "]"));
            var data = Query("SELECT " + list + " FROM dbo.[" + s.Name + "] d JOIN #k k ON k.id=d.[" + key + "]");
            foreach (DataColumn c in data.Columns) { c.ReadOnly = false; c.AutoIncrement = false; }
            var have = data.Rows.Cast<DataRow>().ToDictionary(r => (int)r[0]);
            var fresh = data.Clone();
            var change = data.Clone();
            int missing = 0, there = 0;
            foreach (var r in todo)
            {
                DataRow d;
                var rec = t.Rows[r.Id + s.Shift];
                bool exists = have.TryGetValue(r.Id, out d);
                if (r.Insert && exists) { there++; continue; }
                if (!r.Insert && !exists) { missing++; continue; }
                var target = r.Insert ? fresh : change;
                var w = target.NewRow();
                for (int j = 0; j < s.Cols.Count; j++)
                {
                    var c = s.Cols[j];
                    if (exists) w[j] = d[j];
                    else if (j == 0) w[j] = r.Id;
                    else w[j] = c.Off >= 0 ? Value(s, c, rec) : Parse(c, Default(c));
                }
                if (exists) foreach (var j in Recipe.Range(r.Cols)) w[j] = Value(s, s.Cols[j], rec);
                if (r.Values != "")
                    foreach (var v in r.Values.Split('\x01')) { int e = v.IndexOf('='); int j = int.Parse(v.Substring(0, e)); w[j] = Parse(s.Cols[j], v.Substring(e + 1)); }
                for (int j = 0; j < cols.Count; j++)
                {
                    var c = cols[j].ToLowerInvariant();
                    if (c == "lastmodifyaccount") w[j] = "content-" + R.Version;
                    else if (c == "lastmodifydate") w[j] = DateTime.Now;
                    else if (c == "islock" && r.Insert) w[j] = false;
                }
                target.Rows.Add(w);
            }
            if (missing > 0) Note(T.F("c.n.sqlmissing", s.Name, missing));
            if (there > 0) Log(s.Name + ": " + there + " rows already there");
            var plain = string.Join(",", cols.Select(c => "[" + c + "]"));
            if (change.Rows.Count > 0)
            {
                Exec("SELECT TOP 0 " + plain + " INTO #x FROM dbo.[" + s.Name + "] UNION ALL SELECT TOP 0 " + plain + " FROM dbo.[" + s.Name + "]");
                Bulk(change, "#x");
                Keep(s.Name, "#x k ON k.[" + key + "]=d.[" + key + "]", s.Name);
                Exec("INSERT " + Undone("same") + " VALUES('" + s.Name + "')");
                int n = Exec("UPDATE d SET " + string.Join(",", cols.Skip(1).Select(c => "d.[" + c + "]=x.[" + c + "]")) + " FROM dbo.[" + s.Name + "] d JOIN #x x ON x.[" + key + "]=d.[" + key + "]; DROP TABLE #x");
                if (n < change.Rows.Count) throw new StepFailed(s.Name + ": " + n + " / " + change.Rows.Count);
            }
            if (fresh.Rows.Count > 0)
            {
                if (s.Name.EndsWith("ObjectDB")) newIds.AddRange(fresh.Rows.Cast<DataRow>().Select(r => (int)r[0]));
                Exec("SELECT TOP 0 " + plain + " INTO #x FROM dbo.[" + s.Name + "] UNION ALL SELECT TOP 0 " + plain + " FROM dbo.[" + s.Name + "]");
                Bulk(fresh, "#x");
                bool id = (int)Scalar("SELECT OBJECTPROPERTY(OBJECT_ID('dbo." + s.Name + "'),'TableHasIdentity')") == 1;
                Exec((id ? "SET IDENTITY_INSERT dbo.[" + s.Name + "] ON;" : "") + "INSERT dbo.[" + s.Name + "](" + plain + ") SELECT " + plain + " FROM #x ORDER BY [" + key + "];" + (id ? "SET IDENTITY_INSERT dbo.[" + s.Name + "] OFF;" : ""));
                Exec("INSERT " + Undone("new") + " SELECT '" + s.Name + "',CAST([" + key + "] AS varchar(12)) FROM #x; DROP TABLE #x");
            }
            Exec("DROP TABLE #k");
            Log(s.Name + ": " + fresh.Rows.Count + " new, " + change.Rows.Count + " changed");
        }

        static string Default(Recipe.SqlCol c)
        {
            switch (c.Type) { case "int": case "smallint": case "bit": return "0"; case "real": return "00000000"; case "datetime": return "1900-01-01 00:00:00.000"; default: return ""; }
        }

        static object Parse(Recipe.SqlCol c, string v)
        {
            if (v == "\\N") return DBNull.Value;
            var inv = System.Globalization.CultureInfo.InvariantCulture;
            switch (c.Type)
            {
                case "int": return int.Parse(v, inv);
                case "smallint": return short.Parse(v, inv);
                case "bit": return v == "1";
                case "real": return BitConverter.ToSingle(BitConverter.GetBytes(System.Convert.ToUInt32(v, 16)), 0);
                case "varbinary": { var b = new byte[v.Length / 2]; for (int i = 0; i < b.Length; i++) b[i] = System.Convert.ToByte(v.Substring(2 * i, 2), 16); return b; }
                case "datetime": return DateTime.ParseExact(v, "yyyy-MM-dd HH:mm:ss.fff", inv);
                default: return Regex.Replace(v, @"\\(.)", m => m.Groups[1].Value == "t" ? "\t" : m.Groups[1].Value == "n" ? "\n" : m.Groups[1].Value == "r" ? "\r" : m.Groups[1].Value == "0" ? "\0" : m.Groups[1].Value, RegexOptions.Singleline);
            }
        }

        /// <summary>What a cell of the game table is in the database (the export adds or turns around a few of them).</summary>
        static object Value(Recipe.SqlTable s, Recipe.SqlCol c, byte[] r)
        {
            int o = c.Off;
            if (s.Name == "CampObjectDB" && c.Name.StartsWith("camprelation", StringComparison.OrdinalIgnoreCase)) return string.Concat(r.Skip(o).Take(15).Select(b => (char)(48 + b)));
            switch (c.Type)
            {
                case "int":
                    int v = unchecked(BitConverter.ToInt32(r, o) + c.Add);
                    return s.Name == "NPCObjectDB" && c.Name.Equals("effect", StringComparison.OrdinalIgnoreCase) ? ~v : v;
                case "smallint": return BitConverter.ToInt16(r, o);
                case "bit": return r[o] != 0;
                case "real": return BitConverter.ToSingle(r, o);
                case "varbinary": return r.Skip(o).Take(c.Len).ToArray();
                case "varchar":
                case "nvarchar":
                    int e = o;
                    while (e < r.Length && r[e] != 0) e++;
                    var t = Win.GetString(r, o, e - o);
                    return c.Len > 0 && t.Length > c.Len ? t.Substring(0, c.Len) : t;
                default: throw new StepFailed(s.Name + "." + c.Name + ": " + c.Type);
            }
        }

        void SqlTexts(bool official, HashSet<Recipe.Row> rows, HashSet<string> skipped, Dictionary<string, Dictionary<string, string>> texts)
        {
            if (texts.Count == 0 && newIds.Count == 0) return;
            Exec("CREATE TABLE #s(k varchar(63) COLLATE DATABASE_DEFAULT NOT NULL, l int NOT NULL, t nvarchar(4000) COLLATE DATABASE_DEFAULT NOT NULL); CREATE TABLE #n(k varchar(63) COLLATE DATABASE_DEFAULT NOT NULL, id int NOT NULL); CREATE TABLE #m(a int NOT NULL PRIMARY KEY, b int NOT NULL)");
            var mv = new DataTable(); mv.Columns.Add("a", typeof(int)); mv.Columns.Add("b", typeof(int));
            foreach (var r in rows.Where(r => r.Kind == 'M' && !skipped.Contains(r.Key))) mv.Rows.Add(r.Moved, r.Id);
            Bulk(mv, "#m");
            var names = new DataTable(); names.Columns.Add("k", typeof(string)); names.Columns.Add("id", typeof(int));
            foreach (var i in newIds.Distinct()) names.Rows.Add("Sys" + i + "_name", i);
            Bulk(names, "#n");
            foreach (var l in texts)
            {
                int li = Array.IndexOf(Lang, l.Key);
                if (li < 0) continue;
                var d = new DataTable(); d.Columns.Add("k", typeof(string)); d.Columns.Add("l", typeof(int)); d.Columns.Add("t", typeof(string));
                foreach (var kv in l.Value)
                {
                    if (kv.Key.Length == 0 || kv.Key.Length > 63 || kv.Value.Length > 4000 || kv.Key.Any(c => c > 126)) continue;
                    d.Rows.Add(SysKey.Replace(kv.Key, m => "Sys" + m.Groups[1].Value + "_"), li, kv.Value);
                }
                Bulk(d, "#s");
            }
            Exec("CREATE CLUSTERED INDEX i ON #s(l,k)");
            Exec("SELECT DISTINCT k INTO #k FROM #s UNION SELECT k FROM #n");
            Exec("INSERT #k SELECT d.KeyStr FROM dbo.StringDB d JOIN #m m ON d.KeyStr LIKE 'Sys%' AND SUBSTRING(d.KeyStr,4,7)=CAST(m.a AS varchar(9))+'_' WHERE NOT EXISTS(SELECT 1 FROM #k k WHERE k.k=d.KeyStr)");
            Keep("StringDB", "#k k ON k.k=d.KeyStr", "StringDB");
            Exec("INSERT " + Undone("same") + " VALUES('StringDB')");
            var content = Enumerable.Range(0, 24).Select(i => "Content_Language" + i).ToList();
            var all = Columns("StringDB");
            // our own objects take their texts along to their new number (all languages), the old number is emptied for the official object
            Exec("SELECT " + all + " INTO #o FROM dbo.StringDB d JOIN #m m ON d.KeyStr LIKE 'Sys%' AND SUBSTRING(d.KeyStr,4,7)=CAST(m.a AS varchar(9))+'_'"
                + "; UPDATE o SET orgobjid=CASE WHEN o.orgobjid=m.a THEN m.b ELSE o.orgobjid END,KeyStr='Sys'+CAST(m.b AS varchar(9))+SUBSTRING(o.KeyStr,10,63),UpdateTime=GETDATE() FROM #o o JOIN #m m ON SUBSTRING(o.KeyStr,4,7)=CAST(m.a AS varchar(9))+'_'"
                + "; INSERT " + Undone("new") + " SELECT 'StringDB',KeyStr FROM #o o WHERE NOT EXISTS(SELECT 1 FROM dbo.StringDB d WHERE d.KeyStr=o.KeyStr)"
                + "; INSERT dbo.StringDB(" + all + ") SELECT " + all + " FROM #o o WHERE NOT EXISTS(SELECT 1 FROM dbo.StringDB d WHERE d.KeyStr=o.KeyStr)");
            Exec("UPDATE d SET Content=CASE WHEN d.KeyStr LIKE '%[_]name' THEN d.KeyStr ELSE '' END," + string.Join(",", content.Select(c => c + "=" + (c == "Content_Language4" ? "CASE WHEN d.KeyStr LIKE '%[_]name' THEN d.KeyStr ELSE '' END" : "''"))) + " FROM dbo.StringDB d JOIN #m m ON d.KeyStr LIKE 'Sys%' AND SUBSTRING(d.KeyStr,4,7)=CAST(m.a AS varchar(9))+'_'");
            // new keys
            Exec("SELECT k.k INTO #new FROM #k k WHERE NOT EXISTS(SELECT 1 FROM dbo.StringDB d WHERE d.KeyStr=k.k)"
                + "; INSERT dbo.StringDB(KeyStr,UpdateTime,Type,SubType,OutputLanguage,Translate,orgobjid,Note,Content," + string.Join(",", content) + ") SELECT k,GETDATE(),2,0,0,1,0,''," + "CASE WHEN k LIKE 'Sys%[_]name' THEN k ELSE '' END," + string.Join(",", content.Select(c => c == "Content_Language4" ? "CASE WHEN k LIKE 'Sys%[_]name' THEN k ELSE '' END" : "''")) + " FROM #new"
                + "; INSERT " + Undone("new") + " SELECT 'StringDB',k FROM #new");
            for (int i = 0; i < Lang.Length; i++)
            {
                if (!texts.ContainsKey(Lang[i])) continue;
                Activity(T.F("c.a.sqlp", "StringDB " + Lang[i]), 0.88 + 0.07 * i / Lang.Length);
                Exec("UPDATE d SET Content_Language" + i + "=s.t" + (i == 4 ? ",Content=s.t" : "") + " FROM dbo.StringDB d JOIN #s s ON s.l=" + i + " AND s.k=d.KeyStr WHERE d.Type<>0");
            }
            Exec("UPDATE d SET orgobjid=n.id FROM dbo.StringDB d JOIN #n n ON n.k=d.KeyStr WHERE d.orgobjid<>n.id");
            Log("StringDB: " + Scalar("SELECT COUNT(*) FROM #new") + " new, " + Scalar("SELECT COUNT(*) FROM #k") + " keys in all");
            Exec("DROP TABLE #s; DROP TABLE #n; DROP TABLE #m; DROP TABLE #k; DROP TABLE #o; DROP TABLE #new");
        }

        string Global { get { return "[" + GlobalDb + "].dbo.NPCData"; } }

        /// <summary>Placed characters of ours that got a new number.</summary>
        void Spawned()
        {
            var m = R.Tables["npcobject.db"].Rows.Where(r => r.Kind == 'M').ToList();
            Exec("SELECT TOP 0 DBID,OrgObjID INTO " + Undone("moved") + " FROM " + Global + " UNION ALL SELECT TOP 0 DBID,OrgObjID FROM " + Global);
            foreach (var r in m.Where(r => newTables.ContainsKey("npcobject.db")))
                Exec("INSERT " + Undone("moved") + " SELECT DBID,OrgObjID FROM " + Global + " WHERE OrgObjID=" + r.Moved + " AND NOT EXISTS(SELECT 1 FROM " + Undone("moved") + " x WHERE x.DBID=NPCData.DBID)" + "; UPDATE " + Global + " SET OrgObjID=" + r.Id + " WHERE OrgObjID=" + r.Moved);
        }

        void Spawn(List<string[]> list)
        {
            int zone = int.Parse(list[0][1]);
            // some zones already have a few figures of the first version; more than that, or one of ours: filled before
            var there = Query("SELECT OrgObjID,X,Z FROM " + Global + " WHERE IsDelflag=0 AND ZoneID=" + zone);
            var known = new HashSet<string>(there.Rows.Cast<DataRow>().Select(r => r[0] + ":" + Math.Round(System.Convert.ToDouble(r[1])) + ":" + Math.Round(System.Convert.ToDouble(r[2]))));
            var ci = System.Globalization.CultureInfo.InvariantCulture;
            // the few additions to an old zone (quest people, a portal) only have to be new themselves
            if ((list.Count > 20 && there.Rows.Count > 200) || (list.Count <= 2 && list.Any(p => p[1] == "257") && there.Rows.Count > 0) || list.Any(p => known.Contains(p[2] + ":" + Math.Round(double.Parse(p[4], ci)) + ":" + Math.Round(double.Parse(p[6], ci))))) { Note(T.F("c.n.spawned", zone)); return; }
            var t = Query("SELECT TOP 0 * FROM " + Global);
            foreach (DataColumn c in t.Columns) { c.ReadOnly = false; c.AutoIncrement = false; }
            int id = (int)Scalar("SELECT ISNULL(MAX(DBID),0) FROM " + Global + " WITH (TABLOCKX,HOLDLOCK)");
            var inv = System.Globalization.CultureInfo.InvariantCulture;
            foreach (var p in list)
            {
                // OrgObjID, Mode, X, Y, Z, Dir, AutoPlot, vX, vY, vZ
                var r = t.NewRow();
                foreach (DataColumn c in t.Columns) r[c] = c.DataType == typeof(string) ? (object)"" : c.DataType == typeof(DateTime) ? new DateTime(1900, 1, 1) : System.Convert.ChangeType(0, c.DataType);
                r["DBID"] = ++id; r["OrgObjID"] = int.Parse(p[2]); r["CreateTime"] = DateTime.Now; r["Mode"] = int.Parse(p[3]); r["ZoneID"] = zone;
                r["X"] = float.Parse(p[4], inv); r["Y"] = float.Parse(p[5], inv); r["Z"] = float.Parse(p[6], inv); r["Dir"] = float.Parse(p[7], inv);
                r["LiveTime"] = -1; r["AutoPlot"] = p[8]; r["CreateAccount"] = "content-" + R.Version;
                r["vX"] = float.Parse(p[9], inv); r["vY"] = float.Parse(p[10], inv); r["vZ"] = float.Parse(p[11], inv);
                t.Rows.Add(r);
            }
            Bulk(t, Global);
            foreach (DataRow r in t.Rows) Exec("INSERT " + Undone("new") + " VALUES('NPCData','" + r["DBID"] + "')");
            Log("NPCData zone " + zone + ": " + t.Rows.Count);
        }

        void SqlUndo(string name)
        {
            undoName = name;
            if (Scalar("SELECT OBJECT_ID('" + Undone("new") + "')") is DBNull) throw new StepFailed(T.F("c.e.undosql", name));
            if (!(Scalar("SELECT OBJECT_ID('" + Undone("moved") + "')") is DBNull))
                Exec("UPDATE d SET OrgObjID=m.OrgObjID FROM " + Global + " d JOIN " + Undone("moved") + " m ON m.DBID=d.DBID; DROP TABLE " + Undone("moved"));
            foreach (DataRow r in Query("SELECT DISTINCT tab FROM " + Undone("new")).Rows)
            {
                var t = (string)r[0];
                bool npc = t == "NPCData", str = t == "StringDB";
                var key = npc ? "DBID" : str ? "KeyStr" : KeyOf(t);
                Exec("DELETE d FROM " + (npc ? Global : "dbo.[" + t + "]") + " d JOIN " + Undone("new") + " n ON n.tab='" + t + "' AND " + (str ? "n.id=d.KeyStr" : "CAST(n.id AS int)=d.[" + key + "]"));
            }
            foreach (DataRow r in Query("SELECT tab FROM " + Undone("same")).Rows)
            {
                var t = (string)r[0];
                var key = t == "StringDB" ? "KeyStr" : KeyOf(t);
                var cols = Columns(t).Split(',').Where(c => !c.Equals("[" + key + "]", StringComparison.OrdinalIgnoreCase));
                Exec("UPDATE d SET " + string.Join(",", cols.Select(c => "d." + c + "=o." + c)) + " FROM dbo.[" + t + "] d JOIN " + Undone(t) + " o ON o.[" + key + "]=d.[" + key + "]; DROP TABLE " + Undone(t));
            }
            Exec("DROP TABLE " + Undone("new") + "; DROP TABLE " + Undone("same"));
        }

        string KeyOf(string table) { return R.Sql.First(s => s.Name == table).Cols[0].Name; }

        // ------------------------------------------------------------------ names for the selection list

        /// <summary>id -> name in the given language, read from the official game.</summary>
        public static Dictionary<int, string> Names(Official o, string lang)
        {
            var ix = new Dictionary<string, int>();
            var r = new Dictionary<int, string>();
            foreach (var kv in ReadStrings(o.Data("data\\string_" + lang + ".db"), lang, ix))
            {
                if (!kv.Key.StartsWith("sys") || !kv.Key.EndsWith("_name")) continue;
                int id;
                if (int.TryParse(kv.Key.Substring(3, kv.Key.Length - 8), out id)) r[id] = TextOf(kv.Value);
            }
            return r;
        }
    }
}
