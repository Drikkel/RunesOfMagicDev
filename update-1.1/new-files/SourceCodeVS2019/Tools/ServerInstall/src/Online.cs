using System;
using System.IO;
using System.Linq;
using System.Net;
using System.Security.Cryptography;
using System.Threading;

namespace ServerInstall
{
    /// <summary>Loads the game package from the GitHub release when it does not lie next to the exe.</summary>
    internal static class Online
    {
        public const string Release = "https://github.com/Drikkel/RunesOfMagicDev/releases/download/v1.0/";

        /// <summary>Gets Game.manifest into a temporary folder; null without internet.</summary>
        public static string Manifest()
        {
            try
            {
                var d = Path.Combine(Path.GetTempPath(), "ServerInstall", "online");
                Directory.CreateDirectory(d);
                ServicePointManager.SecurityProtocol |= SecurityProtocolType.Tls12;
                using (var w = new WebClient()) { w.Headers["User-Agent"] = "ServerInstall"; w.DownloadFile(Release + ServerInstall.Manifest.FileName, Path.Combine(d, ServerInstall.Manifest.FileName)); }
                return ServerInstall.Manifest.Read(d) != null ? d : null;
            }
            catch { return null; }
        }

        /// <summary>Loads one volume; a part that is already there is continued.</summary>
        public static void Volume(string dir, Manifest.Volume v, Action<long> progress)
        {
            var f = Path.Combine(dir, v.Name);
            if (File.Exists(f) && new FileInfo(f).Length == v.Size) return;
            var part = f + ".part";
            for (int n = 1; ; n++)
            {
                try
                {
                    long have = File.Exists(part) ? new FileInfo(part).Length : 0;
                    if (have > v.Size) { File.Delete(part); have = 0; }
                    if (have < v.Size)
                    {
                        var rq = (HttpWebRequest)WebRequest.Create(Release + v.Name);
                        rq.UserAgent = "ServerInstall";
                        rq.Timeout = rq.ReadWriteTimeout = 60000;
                        if (have > 0) rq.AddRange(have);
                        using (var rs = (HttpWebResponse)rq.GetResponse())
                        using (var s = rs.GetResponseStream())
                        using (var o = new FileStream(part, have > 0 && rs.StatusCode == HttpStatusCode.PartialContent ? FileMode.Append : FileMode.Create, FileAccess.Write))
                        {
                            var b = new byte[1 << 20];
                            int k;
                            while ((k = s.Read(b, 0, b.Length)) > 0) { o.Write(b, 0, k); n = 1; progress(o.Position); }
                        }
                    }
                    if (new FileInfo(part).Length != v.Size) throw new IOException(v.Name + ": " + new FileInfo(part).Length + " / " + v.Size);
                    using (var sha = SHA256.Create())
                    using (var s = File.OpenRead(part))
                        if (string.Concat(sha.ComputeHash(s).Select(x => x.ToString("x2"))) != v.Sha256) { s.Close(); File.Delete(part); throw new IOException(v.Name + ": SHA-256"); }
                    File.Move(part, f);
                    return;
                }
                catch (Exception ex)
                {
                    if (n >= 5) throw new StepFailed(T.F("c.e.download", v.Name, ex.Message));
                    Thread.Sleep(3000 * n);
                }
            }
        }
    }
}
