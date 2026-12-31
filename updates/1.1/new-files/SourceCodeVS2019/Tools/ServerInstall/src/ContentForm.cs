using System;
using System.Collections.Generic;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Threading;
using System.Windows.Forms;

namespace ServerInstall
{
    /// <summary>The content package inside this exe.</summary>
    internal static class ContentPackage
    {
        public static string Extract()
        {
            var f = Path.Combine(Path.GetTempPath(), "ServerInstall", "Content-" + Guid.NewGuid().ToString("N").Substring(0, 8) + ".zip");
            Directory.CreateDirectory(Path.GetDirectoryName(f));
            using (var s = typeof(ContentPackage).Assembly.GetManifestResourceStream("content.zip"))
            {
                if (s == null) throw new StepFailed(T.F("c.e.package", "content.zip"));
                using (var o = File.Create(f)) s.CopyTo(o);
            }
            return f;
        }
    }

    /// <summary>Choose what is added to the server: where from, what, install. One button leads through the three steps.</summary>
    internal sealed class ContentForm : Form
    {
        readonly string game, dev;
        Recipe recipe;
        string zip;
        int page;                                       // 0 source, 1 choice, 2 progress, 3 result
        Label title, sub, count, act;
        readonly Label[] stepLabels = new Label[3];
        Panel box;
        GoldButton next, back;
        RadioButton rNet, rFolder;
        TextBox tFolder, tFind;
        TreeView tree;
        GoldBar bar;
        TextBox log;
        string source = "";
        bool useFolder, ok;
        string error;
        readonly HashSet<string> units = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        readonly HashSet<string> single = new HashSet<string>(StringComparer.OrdinalIgnoreCase);
        Dictionary<int, string> names;
        Thread worker;
        CancellationTokenSource stop;
        ContentEngine engine;

        public ContentForm(string gameFolder, string devFolder)
        {
            game = gameFolder;
            dev = devFolder;
            AutoScaleDimensions = new SizeF(96f, 96f);
            AutoScaleMode = AutoScaleMode.Dpi;
            Text = T.Get("c.window") + " · " + game;
            FormBorderStyle = FormBorderStyle.FixedSingle;
            MaximizeBox = false;
            StartPosition = FormStartPosition.CenterScreen;
            BackColor = Theme.Bg;
            ClientSize = new Size(820, 680);
            try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }
            for (int i = 0; i < 3; i++) stepLabels[i] = Theme.Label(this, (i + 1) + "  " + T.Get("c.step" + i), 34 + i * 180, 18, 176, 20, Theme.Semi(9.5f), Theme.Faint);
            title = Theme.Label(this, "", 32, 48, 750, 36, Theme.Serif(18f), Theme.Text);
            sub = Theme.Label(this, "", 34, 88, 750, 40, Theme.Ui(9.5f), Theme.Dim);
            box = new Panel { Location = new Point(34, 134), Size = new Size(752, 470), BackColor = Theme.Bg };
            Controls.Add(box);
            Controls.Add(new Panel { Location = new Point(0, 616), Size = new Size(820, 1), BackColor = Theme.Line });
            next = new GoldButton { Location = new Point(820 - 34 - 180, 630), Size = new Size(180, 36) };
            back = new GoldButton { Primary = false, Location = new Point(820 - 34 - 180 - 12 - 160, 630), Size = new Size(160, 36) };
            next.Click += (s, e) => Next();
            back.Click += (s, e) => Back();
            Controls.Add(next); Controls.Add(back);
            Show(0);
        }

        protected override void OnHandleCreated(EventArgs e) { base.OnHandleCreated(e); Theme.DarkTitle(this); }
        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            if (page == 2) { if (stop != null) stop.Cancel(); e.Cancel = true; return; }      // stops at a safe point, then the result page comes
            base.OnFormClosing(e);
        }
        protected override void OnFormClosed(FormClosedEventArgs e) { try { if (zip != null) File.Delete(zip); } catch { } base.OnFormClosed(e); }

        void Show(int p)
        {
            page = p;
            for (int i = 0; i < 3; i++) stepLabels[i].ForeColor = i == Math.Min(p, 2) ? Theme.Gold : i < p ? Theme.Dim : Theme.Faint;
            box.Controls.Clear();
            back.Visible = p == 1 || (p == 0 && ContentEngine.LastRun(game) != null) || (p == 2);
            back.Text = p == 0 ? T.Get("c.undo") : p == 2 ? T.Get("c.cancel") : T.Get("btn.back");
            back.Width = p == 0 ? 260 : 160;
            back.Left = next.Left - 12 - back.Width;
            next.Enabled = back.Enabled = true;
            next.Text = T.Get(p == 3 ? "btn.finish" : p == 1 ? "btn.install" : "btn.next");
            next.Visible = p != 2;
            title.Text = T.Get(p == 3 ? (ok ? "c.p3ok" : "c.p3bad") : "c.p" + p);
            sub.Text = T.Get(p == 3 ? (ok ? "c.p3oks" : "c.p3bads") : "c.p" + p + "s");
            if (p == 0) PageSource(); else if (p == 1) PageChoice(); else if (p == 2) PageRun(); else PageDone();
        }

        // ------------------------------------------------------------------ 1: where from

        void PageSource()
        {
            rNet = Theme.Radio(box, T.Get("c.net"), 0, 4, 740);
            Theme.Label(box, T.Get("c.nets"), 26, 30, 700, 38, Theme.Ui(9f), Theme.Dim);
            rFolder = Theme.Radio(box, T.Get("c.folder"), 0, 82, 740);
            Theme.Label(box, T.Get("c.folders"), 26, 108, 700, 20, Theme.Ui(9f), Theme.Dim);
            tFolder = Theme.Box(box, 26, 134, 560);
            tFolder.Text = source;
            var b = Theme.Link(box, T.Get("btn.browse"), 600, 137, 130);
            b.LinkClicked += (s, e) => { using (var d = new FolderBrowserDialog { SelectedPath = tFolder.Text }) if (d.ShowDialog(this) == DialogResult.OK) { tFolder.Text = d.SelectedPath; rFolder.Checked = true; } };
            tFolder.TextChanged += (s, e) => rFolder.Checked = true;
            rNet.Checked = !useFolder; rFolder.Checked = useFolder;
            Theme.Label(box, T.Get("c.legal"), 0, 190, 740, 60, Theme.Ui(9f), Theme.Dim);
            count = Theme.Label(box, "", 0, 270, 740, 60, Theme.Ui(9.5f), Theme.Red);
        }

        void Back()
        {
            if (page == 1) Show(0);
            else if (page == 2) { back.Enabled = false; stop.Cancel(); }
            else if (page == 0 && DarkDialog.Ask(this, T.F("c.undoask", Path.GetFileName(ContentEngine.LastRun(game))), T.Get("c.undo"), T.Get("btn.back"))) Work(true);
        }

        void Next()
        {
            if (page == 0)
            {
                useFolder = rFolder.Checked;
                source = tFolder.Text.Trim();
                if (useFolder && Official.FindGame(source) == null) { count.Text = T.F("c.e.nogame", source); return; }
                next.Enabled = back.Enabled = false;
                count.ForeColor = Theme.Gold;
                count.Text = T.Get("c.loading");
                var src = useFolder ? source : "";
                new Thread(() =>
                {
                    string err = null;
                    try
                    {
                        if (recipe == null) { zip = ContentPackage.Extract(); recipe = new Recipe(zip); }
                        names = ContentEngine.Names(new Official(src), T.German ? "de" : "eneu");
                    }
                    catch (Exception ex) { err = ex.Message; }
                    Ui(() => { if (err != null) { count.ForeColor = Theme.Red; count.Text = err; next.Enabled = back.Enabled = true; } else Show(1); });
                }) { IsBackground = true }.Start();
            }
            else if (page == 1)
            {
                if (units.Count + single.Count == 0) { count.Text = T.Get("c.nothing"); count.ForeColor = Theme.Red; return; }
                Work(false);
            }
            else Close();
        }

        // ------------------------------------------------------------------ 2: what

        sealed class Entry { public string Unit, RowKey; public List<Recipe.Row> Rows; }

        void PageChoice()
        {
            var all = Theme.Link(box, T.Get("c.all"), 0, 2, 90);
            var ours = Theme.Link(box, T.Get("c.ours"), 96, 2, 190);
            var none = Theme.Link(box, T.Get("c.none"), 290, 2, 90);
            Theme.Label(box, T.Get("c.find"), 424, 3, 70, 20, Theme.Ui(9f), Theme.Dim);
            tFind = Theme.Box(box, 496, 0, 256);
            tFind.KeyDown += (s, e) => { if (e.KeyCode == Keys.Enter) { e.SuppressKeyPress = true; Find(); } };
            tree = new TreeView
            {
                Location = new Point(0, 34), Size = new Size(752, 400), BackColor = Color.FromArgb(22, 22, 27), ForeColor = Theme.Text, BorderStyle = BorderStyle.None, Font = Theme.Ui(9.5f),
                ItemHeight = 24, ShowLines = false, FullRowSelect = false, HideSelection = true, LineColor = Theme.Line, ShowNodeToolTips = true, StateImageList = Marks()
            };
            tree.HandleCreated += (s, e) => SetWindowTheme(((Control)s).Handle, "DarkMode_Explorer", null);
            box.Controls.Add(tree);
            count = Theme.Label(box, "", 0, 444, 752, 22, Theme.Ui(9f), Theme.Dim);
            all.LinkClicked += (s, e) => { foreach (var u in Leaves()) units.Add(u); single.Clear(); Marked(); };
            ours.LinkClicked += (s, e) => { units.Clear(); single.Clear(); foreach (var u in Leaves()) if (u.StartsWith("own_")) units.Add(u); Marked(); };
            none.LinkClicked += (s, e) => { units.Clear(); single.Clear(); Marked(); };
            tree.NodeMouseClick += (s, e) => { if (tree.HitTest(e.Location).Location == TreeViewHitTestLocations.StateImage) Toggle(e.Node); };
            tree.KeyDown += (s, e) => { if (e.KeyCode == Keys.Space && tree.SelectedNode != null) { e.SuppressKeyPress = true; Toggle(tree.SelectedNode); } };
            tree.BeforeExpand += (s, e) => Fill(e.Node);
            Fill();
            // everything is the normal case: only take away what is not wanted
            if (units.Count + single.Count == 0) foreach (var u in Leaves()) units.Add(u);
            Marked();
        }

        [System.Runtime.InteropServices.DllImport("uxtheme.dll", CharSet = System.Runtime.InteropServices.CharSet.Unicode)]
        static extern int SetWindowTheme(IntPtr window, string app, string ids);

        static ImageList Marks()
        {
            var l = new ImageList { ImageSize = new Size(16, 16), ColorDepth = ColorDepth.Depth32Bit };
            for (int i = 0; i < 3; i++)
            {
                var b = new Bitmap(16, 16);
                using (var g = Graphics.FromImage(b))
                using (var pen = new Pen(i == 0 ? Theme.GoldDim : Theme.Gold, 1.4f))
                using (var mark = new Pen(Theme.Gold, 2f))
                using (var fill = new SolidBrush(Theme.Gold))
                {
                    g.SmoothingMode = System.Drawing.Drawing2D.SmoothingMode.AntiAlias;
                    using (var p = Theme.Round(new RectangleF(1.5f, 1.5f, 12.5f, 12.5f), 3f)) g.DrawPath(pen, p);
                    if (i == 1) g.DrawLines(mark, new[] { new PointF(4f, 8f), new PointF(7f, 11f), new PointF(12f, 4.5f) });
                    if (i == 2) g.FillRectangle(fill, 5, 5, 6, 6);
                }
                l.Images.Add(b);
            }
            return l;
        }

        TreeNode Node(TreeNodeCollection to, string text, string unit, List<Recipe.Row> rows = null)
        {
            var n = new TreeNode(text) { Tag = new Entry { Unit = unit, Rows = rows } };
            if (rows != null && rows.Count > 0) n.Nodes.Add(new TreeNode("…"));
            to.Add(n);
            return n;
        }

        void Fill()
        {
            tree.BeginUpdate();
            tree.Nodes.Clear();
            var rows = recipe.Tables.Values.SelectMany(t => t.Rows).GroupBy(r => ContentEngine.UnitOf(r.Group)).ToDictionary(g => g.Key, g => g.ToList());
            var files = recipe.Files.GroupBy(f => f.Group).ToDictionary(g => g.Key, g => g.Count());
            Func<string, int> n = g => rows.ContainsKey(g) ? rows[g].Count : files.ContainsKey(g) ? files[g] : 0;
            var done = new HashSet<string>(ContentEngine.Installed(game));
            Action<TreeNode, string, string, bool> leaf = (p, u, text, list) =>
                Node(p.Nodes, text + (n(u) > 1 ? "  (" + n(u).ToString("N0") + ")" : "") + (done.Contains(u) ? "  ✓ " + T.Get("c.installed") : ""), u, list && rows.ContainsKey(u) ? rows[u].Where(ContentEngine.IsNew).ToList() : null);
            Func<string, TreeNode> top = k => { var t = Node(tree.Nodes, T.Get("c.g." + k), null); t.NodeFont = Theme.Semi(9.5f); t.Text = t.Text; return t; };
            var o = top("own");
            foreach (var u in new[] { "own_client", "own_fights", "own_zones", "own_gm", "own_src" }) leaf(o, u, T.Get("c." + u), false);
            var w = top("fill");
            foreach (var x in recipe.Spawns.GroupBy(s => s[0])) leaf(w, x.Key, T.F("c.fill", recipe.Zones.First(y => y.Id == int.Parse(x.Key.Substring(8))).Name, x.Key.Substring(8), x.Count()), false);
            var z = top("zones");
            foreach (var f in recipe.Zones.Where(x => !x.Own).GroupBy(x => x.Family))
            {
                var p = f.Count() == 1 ? z : Node(z.Nodes, f.Key, null);
                foreach (var x in f) leaf(p, "z" + x.Id, x.Name + "  ·  Zone " + x.Id, true);
            }
            var q = top("quests");
            foreach (var x in new[] { 35, 36, 37, 38, 34, 0 }) leaf(q, "quest" + x, x == 0 ? T.Get("c.questother") : T.F("c.questin", x == 34 ? "Zone 34" : recipe.Zones.First(y => y.Id == x).Name), true);
            var c = top("npc"); leaf(c, "npc", T.Get("c.npc"), true);
            var i = top("items");
            foreach (var u in new[] { "weapon", "armor", "item", "recipe", "card", "suit", "title" }) leaf(i, u, T.Get("c." + u), true);
            var k2 = top("skills"); leaf(k2, "skill", T.Get("c.skill"), true);
            var v = top("upd");
            foreach (var u in new[] { "upd_item", "upd_npc", "upd_quest", "upd_skill", "upd_zone", "upd_text", "upd_system" }) leaf(v, u, T.Get("c." + u), false);
            var g2 = top("gfx");
            foreach (var u in new[] { "gfx_img", "gfx_creature", "gfx_pc", "gfx_fx", "gfx_obj", "gfx_sound", "ui" }) leaf(g2, u, T.Get("c." + u), false);
            o.Expand(); w.Expand(); z.Expand();
            tree.EndUpdate();
            tree.Nodes[0].EnsureVisible();
        }

        string NameOf(Recipe.Row r)
        {
            string s;
            return (names.TryGetValue(r.Id, out s) && s.Trim() != "" && !s.StartsWith("Sys") ? s : T.Get("c.noname")) + "   " + r.Id;
        }

        /// <summary>The single entries of a group are added when it is opened.</summary>
        void Fill(TreeNode n)
        {
            var e = (Entry)n.Tag;
            if (e == null || e.Rows == null || n.Nodes.Count != 1 || n.Nodes[0].Tag != null) return;
            tree.BeginUpdate();
            n.Nodes.Clear();
            n.Nodes.AddRange(e.Rows.Select(r => new TreeNode(NameOf(r)) { Tag = new Entry { Unit = e.Unit, RowKey = r.Key }, StateImageIndex = On(e.Unit, r.Key) ? 1 : 0 }).OrderBy(x => x.Text, StringComparer.CurrentCultureIgnoreCase).ToArray());
            tree.EndUpdate();
        }

        void Find()
        {
            var t = tFind.Text.Trim();
            if (tree.Nodes[0].Tag == null) tree.Nodes.RemoveAt(0);
            if (t.Length < 2) return;
            var hits = recipe.Tables.Values.SelectMany(x => x.Rows).Where(r => ContentEngine.IsNew(r) && r.Group != "auto" && r.Group != "map")
                .Where(r => { string s; return r.Id.ToString() == t || (names.TryGetValue(r.Id, out s) && s.IndexOf(t, StringComparison.CurrentCultureIgnoreCase) >= 0); }).ToList();
            var n = new TreeNode(T.F("c.hits", hits.Count, t)) { NodeFont = Theme.Semi(9.5f), StateImageIndex = -1 };
            foreach (var r in hits.Take(500)) n.Nodes.Add(new TreeNode(NameOf(r) + "   · " + UnitName(ContentEngine.UnitOf(r.Group))) { Tag = new Entry { Unit = ContentEngine.UnitOf(r.Group), RowKey = r.Key } });
            tree.Nodes.Insert(0, n);
            n.Expand();
            Marked();
            tree.TopNode = n;
        }

        string UnitName(string u) { return u.StartsWith("z") ? T.Get("c.g.zones") : u.StartsWith("quest") ? T.Get("c.g.quests") : T.Get("c." + u); }

        IEnumerable<TreeNode> Every(TreeNodeCollection l) { foreach (TreeNode n in l) { yield return n; foreach (var x in Every(n.Nodes)) yield return x; } }
        IEnumerable<string> Leaves() { return Every(tree.Nodes).Select(n => n.Tag as Entry).Where(e => e != null && e.Unit != null && e.RowKey == null).Select(e => e.Unit).Distinct().ToList(); }
        bool On(string unit, string row) { return units.Contains(unit) || single.Contains(row); }

        void Toggle(TreeNode n)
        {
            var e = n.Tag as Entry;
            if (e == null) return;
            if (e.RowKey != null)
            {
                if (units.Contains(e.Unit))         // take one out of a complete group
                {
                    units.Remove(e.Unit);
                    foreach (var r in recipe.Tables.Values.SelectMany(t => t.Rows)) if (ContentEngine.IsNew(r) && ContentEngine.UnitOf(r.Group) == e.Unit && r.Key != e.RowKey) single.Add(r.Key);
                }
                else if (!single.Remove(e.RowKey)) single.Add(e.RowKey);
            }
            else
            {
                var l = e.Unit != null ? new List<string> { e.Unit } : Every(n.Nodes).Select(x => x.Tag as Entry).Where(x => x != null && x.Unit != null && x.RowKey == null).Select(x => x.Unit).ToList();
                bool on = !l.All(units.Contains);
                foreach (var u in l)
                {
                    if (on) units.Add(u); else units.Remove(u);
                    foreach (var r in recipe.Tables.Values.SelectMany(t => t.Rows)) if (single.Count > 0 && ContentEngine.UnitOf(r.Group) == u) single.Remove(r.Key);
                }
                // new objects without their pictures and models would be invisible
                if (on && !l.All(u => u.StartsWith("own_") && !u.StartsWith("own_fill")) && !units.Any(u => u.StartsWith("gfx_"))) foreach (var u in Leaves()) if (u.StartsWith("gfx_")) units.Add(u);
                if (on) foreach (var x in l) foreach (var y in ContentEngine.Needs(x)) units.Add(y);
            }
            Marked();
        }

        void Marked()
        {
            tree.BeginUpdate();
            foreach (TreeNode n in tree.Nodes) if (n.Tag != null) Mark(n); else foreach (TreeNode x in n.Nodes) Mark(x);
            tree.EndUpdate();
            count.ForeColor = Theme.Dim;
            count.Text = units.Count + single.Count == 0 ? T.Get("c.hint") : T.F("c.count", units.Count, single.Count);
        }

        int Mark(TreeNode n)
        {
            var e = (Entry)n.Tag;
            if (e == null) return 0;
            int s;
            if (e.RowKey != null) s = On(e.Unit, e.RowKey) ? 1 : 0;
            else if (e.Unit != null)
            {
                s = units.Contains(e.Unit) ? 1 : single.Count > 0 && e.Rows != null && e.Rows.Any(r => single.Contains(r.Key)) ? 2 : 0;
                foreach (TreeNode x in n.Nodes) Mark(x);
            }
            else { var c = n.Nodes.Cast<TreeNode>().Select(Mark).ToList(); s = c.All(x => x == 1) ? 1 : c.All(x => x == 0) ? 0 : 2; }
            if (n.StateImageIndex != s) n.StateImageIndex = s;
            return s;
        }

        // ------------------------------------------------------------------ 3: do it

        void PageRun()
        {
            act = Theme.Label(box, "", 0, 4, 752, 22, Theme.Ui(9.5f), Theme.Text);
            bar = new GoldBar { Location = new Point(0, 32), Size = new Size(752, 8) };
            box.Controls.Add(bar);
            log = LogBox(56, 410);
        }

        TextBox LogBox(int y, int h)
        {
            var t = new TextBox { Location = new Point(0, y), Size = new Size(752, h), Multiline = true, ReadOnly = true, ScrollBars = ScrollBars.Vertical, BackColor = Color.FromArgb(12, 12, 15), ForeColor = Theme.Dim, BorderStyle = BorderStyle.None, Font = new Font("Consolas", 9f) };
            box.Controls.Add(t);
            return t;
        }

        void Work(bool undo)
        {
            stop = new CancellationTokenSource();
            var what = units.Concat(single.Select(x => "row:" + x)).ToList();
            Show(2);
            if (undo) { title.Text = T.Get("c.undo"); back.Visible = false; }
            worker = new Thread(() =>
            {
                ok = false; error = null;
                try
                {
                    if (recipe == null) { zip = ContentPackage.Extract(); recipe = new Recipe(zip); }
                    engine = new ContentEngine(recipe) { Game = game, Dev = dev, Source = useFolder ? source : "", Cancel = stop.Token };
                    engine.Log = s => { WriteLog(game, s); Ui(() => log.AppendText(s + Environment.NewLine)); };
                    engine.Activity = (s, p) => Ui(() => { act.Text = s; if (p >= 0) bar.Value = p; });
                    if (undo) engine.Undo(); else engine.Install(what);
                    ok = true;
                }
                catch (OperationCanceledException) { error = T.Get("c.cancelled"); }
                catch (Exception ex) { error = ex is StepFailed ? ex.Message : ex.GetType().Name + ": " + ex.Message; WriteLog(game, "FAILED: " + ex); }
                Ui(() => Show(3));
            }) { IsBackground = true, Name = "content" };
            worker.Start();
        }

        public static void WriteLog(string game, string s)
        {
            try { File.AppendAllText(Path.Combine(game, "ServerInstall.log"), DateTime.Now.ToString("HH:mm:ss") + "  [content] " + s + Environment.NewLine); } catch { }
        }

        void PageDone()
        {
            var t = LogBox(4, 440);
            t.Font = Theme.Ui(10f);
            t.ForeColor = Theme.Text;
            var l = new List<string>();
            if (!ok) l.Add(error);
            else l.Add(T.Get("c.after"));
            if (engine != null && engine.Notes.Count > 0) { l.Add(""); l.Add(T.Get("c.notes")); l.AddRange(engine.Notes.Select(n => "• " + n)); }
            t.Text = string.Join(Environment.NewLine, l).Replace("\r\n", "\n").Replace("\n", Environment.NewLine);
        }

        void Ui(Action a)
        {
            if (IsDisposed) return;
            try { if (InvokeRequired) BeginInvoke(a); else a(); } catch (ObjectDisposedException) { } catch (InvalidOperationException) { }
        }
    }
}
