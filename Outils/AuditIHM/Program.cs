using System.Drawing.Imaging;
using System.Reflection;
using System.Text;

namespace AuditIHM;

internal static class Program
{
    private sealed record Ligne(string Chemin, Control C, int Niveau);

    [STAThread]
    private static int Main(string[] args)
    {
        if (args.Length < 2) { Console.WriteLine("Usage: AuditIHM --liste <central.dll> | AuditIHM <central.dll> <sortie> <Type>"); return 1; }
        ApplicationConfiguration.Initialize();
        bool liste = args[0] == "--liste";
        string dll = Path.GetFullPath(liste ? args[1] : args[0]);
        string dossier = Path.GetDirectoryName(dll)!;
        AppDomain.CurrentDomain.AssemblyResolve += (s, e) =>
        {
            string p = Path.Combine(dossier, new AssemblyName(e.Name).Name + ".dll");
            return File.Exists(p) ? Assembly.LoadFrom(p) : null;
        };
        var asm = Assembly.LoadFrom(dll);

        if (liste)
        {
            foreach (var t in asm.GetTypes().Where(t => typeof(Form).IsAssignableFrom(t) && !t.IsAbstract && t.GetConstructor(Type.EmptyTypes) != null).OrderBy(t => t.Name))
                Console.WriteLine(t.FullName);
            return 0;
        }

        string sortie = Path.GetFullPath(args[1]);
        string nom = args[2];
        Directory.CreateDirectory(sortie);
        try
        {
            var t = asm.GetType(nom) ?? asm.GetType("central." + nom);
            var f = (Form)Activator.CreateInstance(t)!;
            f.StartPosition = FormStartPosition.Manual; f.Location = new Point(10, 10); f.ShowInTaskbar = false;
            // AUDIT_TAILLE=LxH : simule un petit écran (fenêtre restaurée à cette taille)
            string taille = Environment.GetEnvironmentVariable("AUDIT_TAILLE");
            f.Show();
            if (!string.IsNullOrEmpty(taille))
            {
                var p = taille.Split('x');
                f.WindowState = FormWindowState.Normal;
                f.Size = new Size(int.Parse(p[0]), int.Parse(p[1]));
            }
            for (int i = 0; i < 8; i++) { Application.DoEvents(); Thread.Sleep(60); }
            if (Environment.GetEnvironmentVariable("AUDIT_ADAPTATION") == "1")
            {
                var ad = asm.GetType("central.AdaptationEcran");
                var ch = asm.GetType("central.Charte");
                for (int k = 0; k < 3; k++) { ch.GetMethod("Surveiller").Invoke(null, new object[] { f }); ad.GetMethod("Surveiller").Invoke(null, new object[] { f }); Application.DoEvents(); Thread.Sleep(120); }
            }

            var lignes = new List<string>();
            lignes.Add("Form;Chemin;Type;Nom;Texte;X;Y;L;H;ParentL;ParentH;Dock;Ancrage;AutoSize;Police;Alertes");
            // ligne de la fenêtre
            var (minX, minY, maxX, maxY) = (int.MaxValue, int.MaxValue, 0, 0);
            Collecter(f, f.GetType().Name, "", lignes, f.ClientSize, ref minX, ref minY, ref maxX, ref maxY);
            // onglets non affichés : on les active un par un
            foreach (var tc in Tous(f).OfType<TabControl>().ToList())
            {
                int sel = tc.SelectedIndex;
                for (int i = 0; i < tc.TabCount; i++)
                {
                    if (i == sel) continue;
                    tc.SelectedIndex = i; Application.DoEvents(); Thread.Sleep(30);
                    var pg = tc.TabPages[i];
                    string chemin = Chemin(pg);
                    int a = int.MaxValue, b = int.MaxValue, c2 = 0, d = 0;
                    foreach (Control enfant in pg.Controls) Collecter(enfant, f.GetType().Name, chemin, lignes, pg.ClientSize, ref a, ref b, ref c2, ref d);
                }
                tc.SelectedIndex = sel; Application.DoEvents();
            }
            File.WriteAllLines(Path.Combine(sortie, f.GetType().Name + ".csv"), lignes, new UTF8Encoding(true));

            // ligne de synthèse de la fenêtre
            double ratio = (maxX > minX && maxY > minY) ? (double)(maxX - minX) * (maxY - minY) / (f.ClientSize.Width * f.ClientSize.Height) : 0;
            File.AppendAllText(Path.Combine(sortie, "_fenetres.csv"),
                $"{f.GetType().Name};{f.Text.Replace(';', ',').Replace("\r\n", " ")};{f.ClientSize.Width};{f.ClientSize.Height};{f.FormBorderStyle};{f.MaximizeBox};{minX};{minY};{maxX};{maxY};{ratio:0.00}\r\n", new UTF8Encoding(true));

            using var bmp = new Bitmap(f.Width, f.Height);
            f.DrawToBitmap(bmp, new Rectangle(0, 0, f.Width, f.Height));
            bmp.Save(Path.Combine(sortie, f.GetType().Name + ".png"), ImageFormat.Png);
            Console.WriteLine($"[OK] {f.GetType().Name} : {lignes.Count - 1} composants");
            f.Close();
        }
        catch (Exception ex) { Console.WriteLine($"[KO] {nom} : {(ex.InnerException ?? ex).Message}"); }
        return 0;
    }

    private static IEnumerable<Control> Tous(Control r)
    {
        foreach (Control c in r.Controls) { yield return c; foreach (var d in Tous(c)) yield return d; }
    }

    private static string Chemin(Control c)
    {
        var parts = new List<string>();
        for (var x = c; x != null && x is not Form; x = x.Parent) parts.Insert(0, string.IsNullOrEmpty(x.Name) ? x.GetType().Name : x.Name);
        return string.Join("/", parts);
    }

    private static void Collecter(Control c, string form, string prefixe, List<string> sortie, Size parentClient,
        ref int minX, ref int minY, ref int maxX, ref int maxY)
    {
        if (c is Form) { foreach (Control e in c.Controls) Collecter(e, form, prefixe, sortie, c.ClientSize, ref minX, ref minY, ref maxX, ref maxY); return; }
        if (!c.Visible && !(c.Parent is TabPage)) return;
        if (c.Parent is Form) { minX = Math.Min(minX, c.Left); minY = Math.Min(minY, c.Top); maxX = Math.Max(maxX, c.Right); maxY = Math.Max(maxY, c.Bottom); }
        var alertes = new List<string>();
        if (c.Dock == DockStyle.None)
        {
            if (c.Right > parentClient.Width + 1 || c.Bottom > parentClient.Height + 1 || c.Left < -1 || c.Top < -1) alertes.Add("HORS_CONTENEUR");
        }
        // chevauchement avec un frère (hors images de fond et panneaux sous-jacents)
        if (c.Parent != null && c.Dock == DockStyle.None && c.Width > 3 && c.Height > 3 && c is not PictureBox)
            foreach (Control s in c.Parent.Controls)
            {
                if (s == c || !s.Visible || s.Dock != DockStyle.None || s is PictureBox || s.Width <= 3 || s.Height <= 3) continue;
                if (string.CompareOrdinal(s.Name, c.Name) < 0 && !string.IsNullOrEmpty(s.Name)) continue;   // chaque paire une seule fois
                var r = Rectangle.Intersect(c.Bounds, s.Bounds);
                if (!r.IsEmpty && r.Width >= 6 && r.Height >= 6 && r.Width * r.Height >= 40) alertes.Add($"CHEVAUCHE:{s.Name}({r.Width}x{r.Height})");
            }
        // texte coupé
        if ((c is Button || c is Label || c is CheckBox || c is RadioButton) && !string.IsNullOrWhiteSpace(c.Text) && c.Width > 4)
        {
            try
            {
                var flags = TextFormatFlags.WordBreak | TextFormatFlags.NoPadding;
                int largeurUtile = Math.Max(1, c.Width - (c is Button ? 10 : (c is CheckBox || c is RadioButton ? 22 : 2)));
                var m = TextRenderer.MeasureText(c.Text, c.Font, new Size(largeurUtile, int.MaxValue), flags);
                if (m.Height > c.Height + 2) alertes.Add($"TEXTE_COUPE({m.Height}>{c.Height})");
                else if (c is Label l && !l.AutoSize && TextRenderer.MeasureText(c.Text.Replace("\r\n", " "), c.Font).Width > c.Width + 2 && m.Height > c.Font.Height * 1.6) alertes.Add("TEXTE_COUPE_LARGEUR");
            }
            catch { }
        }
        string texte = (c.Text ?? "").Replace("\r\n", "\\n").Replace("\n", "\\n").Replace(';', ',');
        if (texte.Length > 40) texte = texte.Substring(0, 40);
        string chemin = (prefixe.Length > 0 ? prefixe + "/" : "") + Chemin(c);
        sortie.Add($"{form};{chemin};{c.GetType().Name};{c.Name};{texte};{c.Left};{c.Top};{c.Width};{c.Height};{parentClient.Width};{parentClient.Height};{c.Dock};{c.Anchor};{(c is Label || c is Button || c is CheckBox ? c.AutoSize.ToString() : "")};{c.Font.Name} {c.Font.SizeInPoints:0.#};{string.Join("|", alertes)}");
        foreach (Control e in c.Controls) { int a = 0, b = 0, d = 0, g = 0; Collecter(e, form, prefixe, sortie, c is TabControl ? c.ClientSize : c.ClientSize, ref a, ref b, ref d, ref g); }
    }
}
