using System;
using System.Collections.Generic;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Net;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading;
using System.Threading.Tasks;

namespace ServerInstall
{
    /// <summary>
    /// The current official game as the source of the content: either the user's own installation (a folder) or the
    /// publisher's patch server, from which only the needed parts are read. Nothing of it is part of this tool.
    /// </summary>
    internal sealed class Official
    {
        const string ListUrl = "https://spark.gameforge.com/api/v1/patching/download/latest/runesofmagic/default?locale=en&architecture=x64&branchToken";
        const string FileHost = "http://patches.gameforge.com";
        internal static readonly Encoding Latin = Encoding.GetEncoding(28591);

        internal sealed class Item { public string Path, Sha1; public long Size; }

        readonly string dir;                        // null = patch server
        readonly Dictionary<string, Item> list = new Dictionary<string, Item>(StringComparer.OrdinalIgnoreCase);
        readonly Dictionary<string, Archive> archives = new Dictionary<string, Archive>(StringComparer.OrdinalIgnoreCase);
        public long BytesRead;
        public CancellationToken Cancel;

        internal struct Pos { public long Off; public long Len; }
        internal sealed class Archive { public string File; public Dictionary<string, Pos> Names = new Dictionary<string, Pos>(StringComparer.OrdinalIgnoreCase); }

        /// <summary>folder = installed official game (contains fdb\data.fdb); null or "" = patch server.</summary>
        public Official(string folder)
        {
            if (!string.IsNullOrEmpty(folder))
            {
                dir = FindGame(folder);
                if (dir == null) throw new StepFailed(T.F("c.e.nogame", folder));
                return;
            }
            ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12;
            ServicePointManager.DefaultConnectionLimit = Math.Max(16, ServicePointManager.DefaultConnectionLimit);
            string json;
            try { using (var w = new WebClient { Encoding = Encoding.UTF8 }) { w.Headers["User-Agent"] = "ServerInstall"; json = w.DownloadString(ListUrl); } }
            catch (Exception ex) { throw new StepFailed(T.F("c.e.nolist", ex.Message)); }
            foreach (Match m in Regex.Matches(json, @"\{[^{}]*""file""[^{}]*\}"))
            {
                var p = Regex.Match(m.Value, @"""path""\s*:\s*""((?:[^""\\]|\\.)*)""");
                var f = Regex.Match(m.Value, @"""file""\s*:\s*""((?:[^""\\]|\\.)*)""");
                var s = Regex.Match(m.Value, @"""size""\s*:\s*(\d+)");
                var h = Regex.Match(m.Value, @"""sha1""\s*:\s*""([0-9a-f]{40})""");
                if (!p.Success || !f.Success || !s.Success || Regex.IsMatch(m.Value, @"""folder""\s*:\s*true")) continue;
                list[Regex.Unescape(f.Groups[1].Value).Replace('/', '\\')] = new Item { Path = Regex.Unescape(p.Groups[1].Value), Size = long.Parse(s.Groups[1].Value), Sha1 = h.Success ? h.Groups[1].Value : "" };
            }
            if (!list.ContainsKey(@"fdb\data.fdb")) throw new StepFailed(T.F("c.e.nolist", "data.fdb"));
        }

        /// <summary>Accepts the game folder itself or a folder above it.</summary>
        public static string FindGame(string folder)
        {
            try
            {
                if (File.Exists(Path.Combine(folder, @"fdb\data.fdb"))) return folder;
                foreach (var d in Directory.GetDirectories(folder)) if (File.Exists(Path.Combine(d, @"fdb\data.fdb"))) return d;
            }
            catch { }
            return null;
        }

        public bool Has(string file) { return dir != null ? File.Exists(Path.Combine(dir, file)) : list.ContainsKey(file); }

        long SizeOf(string file)
        {
            if (!Has(file)) throw new StepFailed(T.F("c.e.nofile", file));
            return dir != null ? new FileInfo(Path.Combine(dir, file)).Length : list[file].Size;
        }

        /// <summary>Reads bytes [from, to) of a file; the patch server is asked up to four times.</summary>
        public byte[] Read(string file, long from, long to)
        {
            Cancel.ThrowIfCancellationRequested();
            var buf = new byte[to - from];
            if (dir != null)
            {
                using (var fs = new FileStream(Path.Combine(dir, file), FileMode.Open, FileAccess.Read, FileShare.ReadWrite, 1 << 16))
                {
                    fs.Position = from;
                    Fill(fs, buf, file);
                }
                Interlocked.Add(ref BytesRead, buf.Length);
                return buf;
            }
            for (int n = 1; ; n++)
            {
                try
                {
                    var rq = (HttpWebRequest)WebRequest.Create(FileHost + list[file].Path);
                    rq.UserAgent = "ServerInstall";
                    rq.Timeout = rq.ReadWriteTimeout = 60000;
                    rq.AddRange(from, to - 1);
                    using (var rs = (HttpWebResponse)rq.GetResponse())
                    using (var st = rs.GetResponseStream())
                    {
                        if (rs.StatusCode != HttpStatusCode.PartialContent && !(from == 0 && to == list[file].Size)) throw new IOException("HTTP " + (int)rs.StatusCode);
                        Fill(st, buf, file);
                    }
                    Interlocked.Add(ref BytesRead, buf.Length);
                    return buf;
                }
                catch (OperationCanceledException) { throw; }
                catch (Exception ex)
                {
                    Cancel.ThrowIfCancellationRequested();
                    if (n >= 4) throw new StepFailed(T.F("c.e.download", file, ex.Message));
                    Thread.Sleep(1000 * n);
                }
            }
        }

        static void Fill(Stream s, byte[] buf, string file)
        {
            int done = 0, k;
            while (done < buf.Length && (k = s.Read(buf, done, buf.Length - done)) > 0) done += k;
            if (done != buf.Length) throw new IOException(file + ": unexpected end");
        }

        /// <summary>Copies a whole file (maps) to a stream in parts of 16 MB.</summary>
        public void Copy(string file, Stream to, Action<long> progress)
        {
            long size = SizeOf(file);
            for (long a = 0; a < size; a += 16 << 20)
            {
                var b = Read(file, a, Math.Min(size, a + (16 << 20)));
                to.Write(b, 0, b.Length);
                if (progress != null) progress(b.Length);
            }
        }

        public Archive Open(string file)
        {
            lock (archives)
            {
                Archive r;
                if (archives.TryGetValue(file, out r)) return r;
                r = ReadIndex(file, SizeOf(@"fdb\" + file), (a, b) => Read(@"fdb\" + file, a, b));
                archives[file] = r;
                return r;
            }
        }

        /// <summary>Index of an .fdb archive: magic, count, count * (type, time, offset), name lengths, names.</summary>
        public static Archive ReadIndex(string file, long size, Func<long, long, byte[]> read)
        {
            var h = read(0, 8);
            if (BitConverter.ToUInt32(h, 0) != 0x46444201) throw new StepFailed(T.F("c.e.format", file));
            int c = BitConverter.ToInt32(h, 4);
            var d = read(8, 12 + 20L * c);
            int textLen = BitConverter.ToInt32(d, 20 * c);
            var t = read(12 + 20L * c, 12 + 20L * c + textLen);
            var e = new List<KeyValuePair<long, string>>(c);
            int p = 0;
            for (int i = 0; i < c; i++)
            {
                int l = BitConverter.ToInt32(d, 16 * c + 4 * i);
                long off = BitConverter.ToUInt32(d, 16 * i + 12);
                if (off != 0) e.Add(new KeyValuePair<long, string>(off, Latin.GetString(t, p, l).ToLowerInvariant()));
                p += l + 1;
            }
            e.Sort((x, y) => x.Key.CompareTo(y.Key));
            var r = new Archive { File = file };
            for (int i = 0; i < e.Count; i++) r.Names[e[i].Value] = new Pos { Off = e[i].Key, Len = (i + 1 < e.Count ? e[i + 1].Key : size) - e[i].Key };
            return r;
        }

        /// <summary>One entry of an archive: header fields and where its data starts.</summary>
        internal struct Rec
        {
            public byte[] D; public int Size, Type, Pack, Raw, Packed, Data;
            public Rec(byte[] d)
            {
                D = d;
                Size = BitConverter.ToInt32(d, 0); Type = BitConverter.ToInt32(d, 4); Pack = BitConverter.ToInt32(d, 8);
                Raw = BitConverter.ToInt32(d, 12); Packed = BitConverter.ToInt32(d, 16);
                Data = 32 + BitConverter.ToInt32(d, 28);
                if (Size < 32 || Size > d.Length || Data > Size) throw new InvalidDataException("archive entry");
            }
            public string Name { get { return Latin.GetString(D, 32, Data - 32).Split('\0')[0].ToLowerInvariant(); } }
            /// <summary>Unpacked content (for images without the 16 byte image header).</summary>
            public byte[] Body()
            {
                int p = Data + (Type == 1 ? 0 : 16), n = Pack != 0 ? Packed : Raw;
                if (p + n > D.Length) throw new InvalidDataException(Name);
                if (Pack == 0) { var r = new byte[n]; Buffer.BlockCopy(D, p, r, 0, n); return r; }
                if (Pack != 3) throw new InvalidDataException(Name + ": packing " + Pack);
                return Inflate(D, p, n, Raw);
            }
        }

        public static byte[] Inflate(byte[] d, int at, int len, int raw)
        {
            var r = new byte[raw];
            using (var s = new DeflateStream(new MemoryStream(d, at + 2, len - 2), CompressionMode.Decompress))   // 2 bytes zlib header
            {
                int done = 0, k;
                while (done < raw && (k = s.Read(r, done, raw - done)) > 0) done += k;
                if (done != raw) throw new InvalidDataException("size " + done + " / " + raw);
            }
            return r;
        }

        /// <summary>Hands over the raw record of every wanted name. Neighbours are read in one go, several parts at once.</summary>
        public void ForEach(string archive, IEnumerable<string> names, Action<string, byte[]> use, Action<long> progress, List<string> missing)
        {
            var ar = Open(archive);
            var want = new List<KeyValuePair<string, Pos>>();
            foreach (var n in names)
            {
                Pos p;
                if (ar.Names.TryGetValue(n, out p)) want.Add(new KeyValuePair<string, Pos>(n, p));
                else lock (missing) missing.Add(archive + ": " + n);
            }
            want.Sort((x, y) => x.Value.Off.CompareTo(y.Value.Off));
            var parts = new List<List<KeyValuePair<string, Pos>>>();
            long start = 0, end = 0;
            foreach (var w in want)
            {
                if (parts.Count == 0 || w.Value.Off - end > 200000 || w.Value.Off + w.Value.Len - start > 24 << 20) { parts.Add(new List<KeyValuePair<string, Pos>>()); start = w.Value.Off; }
                parts[parts.Count - 1].Add(w);
                end = w.Value.Off + w.Value.Len;
            }
            Run(parts, part =>
            {
                long a = part[0].Value.Off, b = part[part.Count - 1].Value.Off + part[part.Count - 1].Value.Len;
                var d = Read(@"fdb\" + archive, a, b);
                foreach (var w in part)
                {
                    var r = new byte[w.Value.Len];
                    Buffer.BlockCopy(d, (int)(w.Value.Off - a), r, 0, r.Length);
                    use(w.Key, r);
                    if (progress != null) progress(r.Length);
                }
            });
        }

        /// <summary>Six at once; the first error is thrown as it is.</summary>
        public static void Run<X>(IEnumerable<X> items, Action<X> work)
        {
            try { Parallel.ForEach(items, new ParallelOptions { MaxDegreeOfParallelism = 6 }, work); }
            catch (AggregateException ex) { System.Runtime.ExceptionServices.ExceptionDispatchInfo.Capture(ex.Flatten().InnerExceptions.OrderBy(e => e is StepFailed ? 0 : 1).First()).Throw(); }
        }

        public byte[] Data(string name)
        {
            var ar = Open("data.fdb");
            Pos p;
            if (!ar.Names.TryGetValue(name, out p)) throw new StepFailed(T.F("c.e.nofile", name));
            return new Rec(Read(@"fdb\data.fdb", p.Off, p.Off + p.Len)).Body();
        }

        /// <summary>A whole file; from the patch server only with the SHA-1 of the file list (the list comes over HTTPS, the files do not).</summary>
        public byte[] Whole(string file)
        {
            var d = Read(file, 0, SizeOf(file));
            if (dir == null)
                using (var sha = System.Security.Cryptography.SHA1.Create())
                    if (string.Concat(sha.ComputeHash(d).Select(b => b.ToString("x2"))) != list[file].Sha1) throw new StepFailed(T.F("c.e.download", file, "SHA-1"));
            return d;
        }
    }

    /// <summary>A game table (.db): 128 byte header, magic, row count, row size, rows by id, column list.</summary>
    internal sealed class Table
    {
        public byte[] Head, Tail;
        public int Size;
        public readonly List<int> Order = new List<int>();
        public readonly Dictionary<int, byte[]> Rows = new Dictionary<int, byte[]>();

        public Table(byte[] d, string name)
        {
            if (d.Length < 140 || BitConverter.ToInt32(d, 128) != 25494) throw new StepFailed(T.F("c.e.format", name));
            Head = d.Take(128).ToArray();
            int n = BitConverter.ToInt32(d, 132);
            Size = BitConverter.ToInt32(d, 136);
            for (int i = 0; i < n; i++)
            {
                var r = new byte[Size];
                Buffer.BlockCopy(d, 140 + i * Size, r, 0, Size);
                int g = BitConverter.ToInt32(r, 0);
                Order.Add(g);
                Rows[g] = r;
            }
            Tail = d.Skip(140 + n * Size).ToArray();
        }

        public byte[] Save()
        {
            var keys = Rows.Keys.ToList();
            var known = new HashSet<int>(Order);
            // tables are searched by id: keep the order, or sort when it was sorted before
            bool sorted = true;
            for (int i = 1; i < Order.Count && sorted; i++) sorted = Order[i - 1] < Order[i];
            if (sorted) keys.Sort();
            else keys = Order.Where(Rows.ContainsKey).Concat(keys.Where(k => !known.Contains(k)).OrderBy(k => k)).ToList();
            var m = new MemoryStream(140 + keys.Count * Size + Tail.Length);
            m.Write(Head, 0, 128);
            foreach (var v in new[] { 25494, keys.Count, Size }) m.Write(BitConverter.GetBytes(v), 0, 4);
            foreach (var k in keys) m.Write(Rows[k], 0, Size);
            m.Write(Tail, 0, Tail.Length);
            return m.ToArray();
        }
    }

    internal static class Crc
    {
        static readonly uint[] Tab = Make();
        static uint[] Make()
        {
            var t = new uint[256];
            for (uint i = 0; i < 256; i++) { uint c = i; for (int k = 0; k < 8; k++) c = (c & 1) != 0 ? 0xEDB88320 ^ (c >> 1) : c >> 1; t[i] = c; }
            return t;
        }
        public static uint Of(byte[] d) { return Of(d, 0, d.Length); }
        public static uint Of(byte[] d, int at, int n)
        {
            uint c = 0xFFFFFFFF;
            for (int i = at; i < at + n; i++) c = Tab[(c ^ d[i]) & 255] ^ (c >> 8);
            return c ^ 0xFFFFFFFF;
        }
    }
}
