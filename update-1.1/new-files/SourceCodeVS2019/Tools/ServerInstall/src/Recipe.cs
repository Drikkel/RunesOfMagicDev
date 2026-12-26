using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Text;

namespace ServerInstall
{
    /// <summary>
    /// The content package (Content-1.1.zip): our own files, and the recipe for the official content. The recipe only says
    /// which rows, columns, texts and files are taken over from the official game, never what is in them.
    /// </summary>
    internal sealed class Recipe
    {
        internal sealed class Seg { public int To, From, Len; }
        internal sealed class Row
        {
            public TableDef T; public char Kind; public int Id, Moved; public uint Old, OldMoved, New; public string Group, Ops, Fix;
            public string Key { get { return T.Name + ":" + Id; } }
        }
        internal sealed class TableDef
        {
            public string Name; public int Size, OffSize; public uint OffTail; public byte[] Blank; public List<Seg> Map = new List<Seg>();
            public readonly List<Row> Rows = new List<Row>(); public readonly Dictionary<int, Row> ById = new Dictionary<int, Row>();
        }
        internal sealed class SqlCol { public string Name, Type; public int Len, Off, Add; public bool Null; }
        internal sealed class SqlRow { public bool Insert; public int Id; public string Cols; public string Values; }
        internal sealed class SqlTable { public string Name, Table; public int Shift; public List<SqlCol> Cols = new List<SqlCol>(); public List<SqlRow> Rows = new List<SqlRow>(); }
        internal sealed class Text { public string Key; public bool Exists; public uint Old; public string From; }
        internal sealed class FileDef { public bool Image, Loose; public string Path, Source, Group; public int Size; public uint Crc, Old; }
        internal sealed class ZoneDef { public int Id; public string Name, Family, Section; public bool Own; public string[] Maps; public byte[] Ini; }
        internal sealed class OwnFile { public string Unit, Root, Path, Entry; }

        public readonly Dictionary<string, TableDef> Tables = new Dictionary<string, TableDef>(StringComparer.OrdinalIgnoreCase);
        public readonly List<SqlTable> Sql = new List<SqlTable>();
        public readonly Dictionary<int, int> Moves = new Dictionary<int, int>();       // own ids that made room for official ones
        public readonly Dictionary<string, List<Text>> Texts = new Dictionary<string, List<Text>>();
        public readonly List<FileDef> Files = new List<FileDef>();
        public readonly List<ZoneDef> Zones = new List<ZoneDef>();
        public readonly List<OwnFile> Own = new List<OwnFile>();
        public readonly List<string[]> OwnTexts = new List<string[]>();                // unit, key, text
        public readonly List<string[]> Spawns = new List<string[]>();                  // unit, zone, columns of NPCData
        public string Version = "";
        readonly string zipPath;

        public Recipe(string zip)
        {
            zipPath = zip;
            using (var z = ZipFile(zip))
            {
                Version = string.Join("", Lines(z, "recipe/version.txt")).Trim();
                ReadTables(z); ReadSql(z); ReadTexts(z);
                foreach (var p in Lines(z, "recipe/files.txt").Select(l => l.Split('\t')))
                    Files.Add(new FileDef { Image = p[0] != "F", Loose = p[0] == "P", Path = p[0] == "P" ? p[1].Replace('/', '\\') : p[1], Source = p[2], Size = int.Parse(p[3]), Crc = uint.Parse(p[4]), Old = uint.Parse(p[5]), Group = p[6] });
                foreach (var p in Lines(z, "recipe/zones.txt").Select(l => l.Split('\t')))
                    Zones.Add(new ZoneDef { Id = int.Parse(p[0]), Name = p[1], Family = p[2], Section = p[3], Maps = p[4].Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries), Ini = Convert.FromBase64String(p[5]), Own = p.Length > 6 });
                foreach (var p in Lines(z, "own/files.txt").Select(l => l.Split('\t')))
                    Own.Add(new OwnFile { Unit = p[0], Root = p[1], Path = p[2], Entry = "own/files/" + p[1] + "/" + p[2] });
                OwnTexts.AddRange(Lines(z, "own/texts.txt").Select(l => l.Split('\t')));
                Spawns.AddRange(Lines(z, "own/spawns.txt").Select(l => l.Split('\t')));
            }
        }

        static ZipArchive ZipFile(string f) { return new ZipArchive(new FileStream(f, FileMode.Open, FileAccess.Read, FileShare.Read), ZipArchiveMode.Read); }

        static IEnumerable<string> Lines(ZipArchive z, string name)
        {
            var e = z.GetEntry(name);
            if (e == null) throw new StepFailed(T.F("c.e.package", name));
            using (var r = new StreamReader(e.Open(), new UTF8Encoding(false)))
            {
                string l;
                while ((l = r.ReadLine()) != null) if (l != "") yield return l;
            }
        }

        /// <summary>Unpacks our own files of the chosen units into a folder.</summary>
        public void UnpackOwn(IEnumerable<OwnFile> files, Func<OwnFile, string> target)
        {
            using (var z = ZipFile(zipPath))
                foreach (var f in files)
                {
                    var e = z.GetEntry(f.Entry);
                    if (e == null) throw new StepFailed(T.F("c.e.package", f.Entry));
                    var t = target(f);
                    Directory.CreateDirectory(Path.GetDirectoryName(t));
                    using (var s = e.Open()) using (var d = File.Create(t)) s.CopyTo(d);
                }
        }

        void ReadTables(ZipArchive z)
        {
            TableDef t = null;
            foreach (var l in Lines(z, "recipe/tables.txt"))
            {
                var p = l.Split('\t');
                if (p[0] == "T")
                {
                    t = new TableDef { Name = p[1], Size = int.Parse(p[2]), OffSize = int.Parse(p[3]), OffTail = uint.Parse(p[4]) };
                    t.Blank = new byte[t.Size];
                    using (var d = new DeflateStream(new MemoryStream(Convert.FromBase64String(p[5])), CompressionMode.Decompress))
                    { int n = 0, k; while (n < t.Size && (k = d.Read(t.Blank, n, t.Size - n)) > 0) n += k; }
                    foreach (var s in p[6].Split(' ')) { var q = s.Split(':'); t.Map.Add(new Seg { To = int.Parse(q[0]), From = int.Parse(q[1]), Len = int.Parse(q[2]) }); }
                    Tables[t.Name] = t;
                    continue;
                }
                var r = new Row { T = t, Kind = p[0][0], Id = int.Parse(p[1]), Moved = int.Parse(p[2]), Old = uint.Parse(p[3]), OldMoved = uint.Parse(p[4]), New = uint.Parse(p[5]), Group = p[6], Ops = p[7], Fix = p[8] };
                t.Rows.Add(r);
                t.ById[r.Id] = r;
            }
        }

        void ReadSql(ZipArchive z)
        {
            SqlTable t = null;
            foreach (var l in Lines(z, "recipe/sql.txt"))
            {
                var p = l.Split('\t');
                if (p[0] == "S")
                {
                    t = new SqlTable { Name = p[1], Table = p[2], Shift = int.Parse(p[3]) };
                    foreach (var c in p[4].Split(' '))
                    {
                        var q = c.Split(':');
                        t.Cols.Add(new SqlCol { Name = q[0], Type = q[1], Len = int.Parse(q[2]), Null = q[3] == "1", Off = int.Parse(q[4]), Add = int.Parse(q[5]) });
                    }
                    Sql.Add(t);
                }
                else t.Rows.Add(new SqlRow { Insert = p[0] == "i", Id = int.Parse(p[1]), Cols = p[2], Values = p[3] });
            }
        }

        void ReadTexts(ZipArchive z)
        {
            string[] keys;
            using (var r = new StreamReader(z.GetEntry("recipe/keys.txt").Open(), Official.Latin)) keys = r.ReadToEnd().Split('\n');
            List<Text> cur = null;
            int i = -1;
            foreach (var l in Lines(z, "recipe/texts.txt"))
            {
                var p = l.Split('\t');
                if (p[0] == "K") { Moves[int.Parse(p[1])] = int.Parse(p[2]); continue; }
                if (p[0] == "L") { Texts[p[1]] = cur = new List<Text>(); i = -1; continue; }
                i += int.Parse(p[0].Substring(1));
                cur.Add(new Text { Key = keys[i], Exists = p[1] != "", Old = p[1] == "" ? 0 : Convert.ToUInt32(p[1], 16), From = p.Length > 2 ? p[2] : null });
            }
        }

        public static IEnumerable<int> Range(string s)
        {
            foreach (var x in s.Split(new[] { ',' }, StringSplitOptions.RemoveEmptyEntries))
            {
                var q = x.Split('-');
                for (int a = int.Parse(q[0]), b = int.Parse(q[q.Length - 1]); a <= b; a++) yield return a;
            }
        }

        static byte[] Hex(string s) { var b = new byte[s.Length / 2]; for (int i = 0; i < b.Length; i++) b[i] = Convert.ToByte(s.Substring(2 * i, 2), 16); return b; }

        /// <summary>Runs the operations of a row: s = columns of the map, c = copy from the official row, l = own value.</summary>
        public static void Do(string ops, TableDef t, byte[] row, byte[] off)
        {
            foreach (var o in ops.Split(new[] { ' ' }, StringSplitOptions.RemoveEmptyEntries))
            {
                if (o[0] == 's') foreach (var i in Range(o.Substring(1))) { var m = t.Map[i]; Buffer.BlockCopy(off, m.From, row, m.To, m.Len); }
                else
                {
                    var q = o.Substring(1).Split(':');
                    if (o[0] == 'c') Buffer.BlockCopy(off, int.Parse(q[1]), row, int.Parse(q[0]), int.Parse(q[2]));
                    else { var h = Hex(q[1]); Buffer.BlockCopy(h, 0, row, int.Parse(q[0]), h.Length); }
                }
            }
        }

        /// <summary>The finished row, or null when our row of that id was changed by the user (then it stays as it is).</summary>
        public static byte[] Build(Row r, Table own, byte[] off, bool official)
        {
            byte[] cur;
            own.Rows.TryGetValue(r.Kind == 'M' ? r.Moved : r.Id, out cur);
            switch (r.Kind)
            {
                case 'M':
                    if (cur == null) return null;
                    cur = (byte[])cur.Clone();
                    Do(r.Ops, r.T, cur, null);
                    return cur;
                case 'O':                                     // a complete row of our own
                    cur = (byte[])r.T.Blank.Clone();
                    Do(r.Ops, r.T, cur, null);
                    return cur;
                case 'U':
                    if (cur == null) return null;
                    uint c = Crc.Of(cur);
                    if (c == r.New) return cur;
                    if (c != r.Old && (r.OldMoved == 0 || c != r.OldMoved)) return null;
                    cur = (byte[])cur.Clone();
                    if (c == r.Old) Do(r.Fix, r.T, cur, null);
                    if (official) Do(r.Ops, r.T, cur, off);
                    return cur;
                default:
                    if (off == null) return null;
                    cur = (byte[])r.T.Blank.Clone();
                    if (!r.Ops.StartsWith("c0:0:")) foreach (var m in r.T.Map) if (!(r.T.Name == "learnmagic.db" && m.To >= 176)) Buffer.BlockCopy(off, m.From, cur, m.To, m.Len);
                    Do(r.Ops, r.T, cur, off);
                    return cur;
            }
        }
    }
}
