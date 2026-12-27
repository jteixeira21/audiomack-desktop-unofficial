using System;
using System.Drawing;
using System.IO;
using System.Windows.Forms;
using Microsoft.Web.WebView2.Core;
using Microsoft.Web.WebView2.WinForms;

[assembly: System.Reflection.AssemblyTitle("Audiomack")]
[assembly: System.Reflection.AssemblyProduct("Audiomack")]

class AudiomackApp : Form
{
    WebView2 view;
    string dataDir;
    string sizeFile;
    double savedZoom = 1.0;

    [STAThread]
    static void Main()
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        Application.Run(new AudiomackApp());
    }

    AudiomackApp()
    {
        dataDir = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "AudiomackLite", "data");
        sizeFile = Path.Combine(dataDir, "window.txt");
        Directory.CreateDirectory(dataDir);

        Text = "Audiomack";
        BackColor = Color.Black;
        try { Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath); } catch { }
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(480, 820);
        RestoreWindow();

        view = new WebView2();
        view.Dock = DockStyle.Fill;
        view.DefaultBackgroundColor = Color.Black;
        Controls.Add(view);

        Load += OnLoad;
        Resize += OnResize;
        FormClosing += delegate { SaveWindow(); };
    }

    async void OnLoad(object sender, EventArgs e)
    {
        try
        {
            var opts = new CoreWebView2EnvironmentOptions("--disable-extensions --process-per-site --disable-background-networking");
            var env = await CoreWebView2Environment.CreateAsync(null, dataDir, opts);
            await view.EnsureCoreWebView2Async(env);
            if (savedZoom > 0.24 && savedZoom < 5.01) view.ZoomFactor = savedZoom;
            var s = view.CoreWebView2.Settings;
            s.AreDevToolsEnabled = false;
            s.IsStatusBarEnabled = false;
            s.AreDefaultContextMenusEnabled = true;
            // Popups / "open in new window" links stay in this window
            view.CoreWebView2.NewWindowRequested += delegate(object o, CoreWebView2NewWindowRequestedEventArgs a)
            {
                a.Handled = true;
                view.CoreWebView2.Navigate(a.Uri);
            };
            view.CoreWebView2.Navigate("https://audiomack.com");
        }
        catch (Exception ex)
        {
            MessageBox.Show("Couldn't start Audiomack.\n\n" + ex.Message +
                "\n\nIf it mentions WebView2, install the Microsoft Edge WebView2 Runtime and try again.",
                "Audiomack", MessageBoxButtons.OK, MessageBoxIcon.Error);
            Close();
        }
    }

    // Use less memory while minimized (music keeps playing)
    void OnResize(object sender, EventArgs e)
    {
        if (view == null || view.CoreWebView2 == null) return;
        try
        {
            view.CoreWebView2.MemoryUsageTargetLevel = WindowState == FormWindowState.Minimized
                ? CoreWebView2MemoryUsageTargetLevel.Low
                : CoreWebView2MemoryUsageTargetLevel.Normal;
        }
        catch { }
    }

    void RestoreWindow()
    {
        try
        {
            if (!File.Exists(sizeFile)) return;
            var p = File.ReadAllText(sizeFile).Split(',');
            var r = new Rectangle(int.Parse(p[0]), int.Parse(p[1]), int.Parse(p[2]), int.Parse(p[3]));
            if (p.Length > 5) double.TryParse(p[5], System.Globalization.NumberStyles.Float, System.Globalization.CultureInfo.InvariantCulture, out savedZoom);
            foreach (var scr in Screen.AllScreens)
            {
                if (scr.WorkingArea.IntersectsWith(r) && r.Width > 200 && r.Height > 200)
                {
                    StartPosition = FormStartPosition.Manual;
                    Bounds = r;
                    if (p.Length > 4 && p[4] == "1") WindowState = FormWindowState.Maximized;
                    return;
                }
            }
        }
        catch { }
    }

    void SaveWindow()
    {
        try
        {
            var r = WindowState == FormWindowState.Normal ? Bounds : RestoreBounds;
            double z = 1.0;
            try { if (view != null && view.CoreWebView2 != null) z = view.ZoomFactor; } catch { }
            File.WriteAllText(sizeFile, r.X + "," + r.Y + "," + r.Width + "," + r.Height + "," +
                (WindowState == FormWindowState.Maximized ? "1" : "0") + "," +
                z.ToString(System.Globalization.CultureInfo.InvariantCulture));
        }
        catch { }
    }
}
