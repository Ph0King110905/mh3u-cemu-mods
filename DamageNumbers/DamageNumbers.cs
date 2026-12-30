// Floating damage numbers for MH3U USA v32 on Cemu. Only reads game memory.
// Build from this folder:
//   & "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe" /nologo /target:winexe /platform:x64 /optimize+ /r:System.Drawing.dll /r:System.Windows.Forms.dll /out:DamageNumbers.exe DamageNumbers.cs
// Usage: DamageNumbers.exe
//        Cemu open: shows the numbers. Cemu closed: starts Cemu and the game, after
//        asking once where they are (saved in DamageNumbers.txt next to this file).
//    or: DamageNumbers.exe <Cemu data folder>
//    or: DamageNumbers.exe --launch <Cemu.exe> <game file> [Cemu data folder]
//        starts the game if that Cemu is not open yet, and closes along with it
using System;
using System.Collections.Generic;
using System.Diagnostics;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;
using System.IO;
using System.Runtime.InteropServices;
using System.Text.RegularExpressions;
using System.Threading;
using System.Windows.Forms;

struct Vec {
    public double X, Y, Z;
    public Vec(double x, double y, double z) { X = x; Y = y; Z = z; }
    public static Vec operator -(Vec a, Vec b) { return new Vec(a.X - b.X, a.Y - b.Y, a.Z - b.Z); }
    public double Dot(Vec b) { return X * b.X + Y * b.Y + Z * b.Z; }
    public Vec Cross(Vec b) { return new Vec(Y * b.Z - Z * b.Y, Z * b.X - X * b.Z, X * b.Y - Y * b.X); }
    public Vec Unit() { double n = Math.Sqrt(Dot(this)); return n < 1e-9 ? this : new Vec(X / n, Y / n, Z / n); }
}

class Camera {
    public Vec Pos, Up, Target;
    public double Fov, Aspect; // vertical, in degrees
    // Result is 0..1 across the 16:9 picture, y down. False when behind the camera.
    public bool Project(Vec p, out double sx, out double sy) {
        Vec f = (Target - Pos).Unit(), r = f.Cross(Up).Unit(), u = r.Cross(f), d = p - Pos;
        double z = d.Dot(f), t = Math.Tan(Fov * Math.PI / 360);
        sx = sy = 0;
        if (!(z > 1) || !(t > 0) || !(Aspect > 0)) return false;
        sx = 0.5 + d.Dot(r) / (z * t * Aspect) / 2;
        sy = 0.5 - d.Dot(u) / (z * t) / 2;
        return sx > -0.1 && sx < 1.1 && sy > -0.1 && sy < 1.1;
    }
}

class Popup {
    public int Status; public int Damage, Strength;
    public bool Mine;
    public Vec At;
    public double Shift;
    public DateTime Born;
}

class Overlay : Form {
    const int HeaderSize = 16, HitSize = 32, HitCount = 16;
    const uint CameraManager = 0x103D2F38;
    const double Life = 1.1;

    [StructLayout(LayoutKind.Sequential)] struct Rect { public int L, T, R, B; }
    delegate bool Visitor(IntPtr w, IntPtr arg);
    [DllImport("kernel32.dll")] static extern IntPtr OpenProcess(int access, bool inherit, int id);
    [DllImport("kernel32.dll")] static extern bool ReadProcessMemory(IntPtr p, IntPtr a, byte[] b, IntPtr n, IntPtr got);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr p);
    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern bool EnumWindows(Visitor fn, IntPtr arg);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr w, out int pid);
    [DllImport("user32.dll")] static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr w);
    [DllImport("user32.dll")] static extern bool IsIconic(IntPtr w);
    [DllImport("user32.dll")] static extern bool GetClientRect(IntPtr w, out Rect r);
    [DllImport("user32.dll")] static extern bool ClientToScreen(IntPtr w, ref Point p);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr w, int mode);
    [DllImport("user32.dll")] static extern bool SetWindowPos(IntPtr w, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll", EntryPoint="SetWindowLongPtrW", SetLastError=true)] static extern IntPtr SetOwnerWindow(IntPtr w, int index, IntPtr owner);
    [DllImport("user32.dll")] static extern IntPtr GetDC(IntPtr w);
    [DllImport("user32.dll")] static extern int ReleaseDC(IntPtr w, IntPtr d);
    [DllImport("gdi32.dll")] static extern IntPtr CreateCompatibleDC(IntPtr d);
    [DllImport("gdi32.dll")] static extern bool DeleteDC(IntPtr d);
    [DllImport("gdi32.dll")] static extern bool DeleteObject(IntPtr h);
    [DllImport("gdi32.dll")] static extern IntPtr SelectObject(IntPtr d, IntPtr o);
    [DllImport("user32.dll")] static extern bool UpdateLayeredWindow(IntPtr w, IntPtr d, ref Point xy, ref Size sz, IntPtr src, ref Point start, int key, ref int blend, int flags);

    // Layered, click-through, no focus, no taskbar button, always on top
    protected override CreateParams CreateParams { get { var c = base.CreateParams; c.ExStyle |= 0x080800A8; return c; } }
    protected override bool ShowWithoutActivation { get { return true; } }

    readonly Process game;
    readonly IntPtr handle;
    readonly long mem, block;
    readonly List<Popup> popups = new List<Popup>();
    readonly System.Windows.Forms.Timer timer = new System.Windows.Forms.Timer();
    readonly Random random = new Random();
    uint seen;
    bool synced, shown;
    IntPtr ownerWindow;
    DateTime lastSeen = DateTime.UtcNow;

    static uint U(byte[] a, int o) { return (uint)(a[o] << 24 | a[o + 1] << 16 | a[o + 2] << 8 | a[o + 3]); }
    static float F(byte[] a, int o) { return BitConverter.ToSingle(new byte[] { a[o + 3], a[o + 2], a[o + 1], a[o] }, 0); }
    static bool Finite(Vec v) { double s = v.X + v.Y + v.Z; return !double.IsNaN(s) && !double.IsInfinity(s); }
    static bool Pointer(uint a) { return a >= 0x10000000 && a < 0x50000000; }
    static byte[] Read(IntPtr h, long at, int n) {
        var b = new byte[n];
        return ReadProcessMemory(h, new IntPtr(at), b, new IntPtr(n), IntPtr.Zero) ? b : null;
    }
    byte[] Guest(uint at, int n) { return Read(handle, mem + at, n); }

    Camera ReadCamera() {
        byte[] b = Guest(CameraManager, 4);
        if (b == null || !Pointer(U(b, 0))) return null;
        b = Guest(U(b, 0) + 0x54, 4);
        if (b == null || !Pointer(U(b, 0))) return null;
        b = Guest(U(b, 0) + 0x30, 0x3C);
        if (b == null) return null;
        var c = new Camera();
        c.Aspect = F(b, 0x08); c.Fov = F(b, 0x0C);
        c.Pos = new Vec(F(b, 0x10), F(b, 0x14), F(b, 0x18));
        c.Up = new Vec(F(b, 0x20), F(b, 0x24), F(b, 0x28));
        c.Target = new Vec(F(b, 0x30), F(b, 0x34), F(b, 0x38));
        if (!(c.Aspect > 0.5 && c.Aspect < 4)) c.Aspect = 16.0 / 9;
        return c.Fov > 1 && c.Fov < 170 && Finite(c.Pos) && Finite(c.Up) && Finite(c.Target) ? c : null;
    }

    void ReadHits() {
        byte[] a = Read(handle, block, HeaderSize + HitCount * HitSize);
        if (a == null || !Marked(a)) { synced = false; return; }
        lastSeen = DateTime.UtcNow;
        uint total = U(a, 12);
        if (!synced || total < seen) { seen = total; synced = true; return; }
        if (total - seen > HitCount) seen = total - HitCount;
        while (seen < total) {
            int o = HeaderSize + (int)(seen % HitCount) * HitSize;
            if (U(a, o) != seen + 1) break; // still being written: try again next frame
            seen++;
            uint info = U(a, o + 28);
            var p = new Popup();
            p.Damage = (int)U(a, o + 8);
            p.At = new Vec(F(a, o + 16), F(a, o + 20), F(a, o + 24));
            p.Mine = (info & 255) == 1;
            p.Strength = (int)(info >> 16 & 255); p.Status = (int)(info >> 8 & 255);
            p.Shift = random.NextDouble() * 2 - 1;
            p.Born = DateTime.UtcNow;
            if (p.Damage > 0 && Finite(p.At)) popups.Add(p);
        }
    }

    IntPtr GameWindow() {
        IntPtr best = IntPtr.Zero;
        long area = 0;
        EnumWindows(delegate(IntPtr w, IntPtr arg) {
            int pid; Rect r;
            GetWindowThreadProcessId(w, out pid);
            if (pid == game.Id && IsWindowVisible(w) && !IsIconic(w) && GetClientRect(w, out r) && (long)r.R * r.B > area) {
                area = (long)r.R * r.B; best = w;
            }
            return true;
        }, IntPtr.Zero);
        return best;
    }

    static void DrawPopup(Graphics g, Popup p, double x, double y, double age, float unit) {
        double pop = age < 0.10 ? 1.45 - 4.5 * age : 1;
        double alpha = age < 0.65 ? 1 : Math.Max(0, 1 - (age - 0.65) / (Life - 0.65));
        int a = (int)(255 * alpha);
        // Hit strength 3 and up is a strong hit, 0 is a bounce.
        Color ink = p.Status == 128 ? Color.FromArgb(a,255,164,44) : p.Status == 129 ? Color.FromArgb(a,208,130,245) : !p.Mine ? Color.FromArgb(a, 150, 200, 235)
            : p.Strength >= 4 ? Color.FromArgb(a, 255, 122, 48)
            : p.Strength == 3 ? Color.FromArgb(a, 255, 208, 74)
            : p.Strength == 0 ? Color.FromArgb(a, 190, 190, 190)
            : Color.FromArgb(a, 255, 255, 255);
        float size = (float)(unit * (p.Mine ? 1 : 0.75) * (p.Strength >= 4 ? 1.2 : 1) * pop);
        using (var path = new GraphicsPath())
        using (var family = new FontFamily("Segoe UI"))
        using (var format = new StringFormat())
        using (var edge = new Pen(Color.FromArgb(a * 4 / 5, 12, 14, 18), size * 0.16f))
        using (var fill = new SolidBrush(ink)) {
            format.Alignment = StringAlignment.Center;
            format.LineAlignment = StringAlignment.Center;
            edge.LineJoin = LineJoin.Round;
            path.AddString((p.Status == 128 ? "BLAST " : p.Status == 129 ? "POISON " : "") + p.Damage.ToString(), family, (int)FontStyle.Bold, size, new PointF((float)x, (float)y), format);
            g.DrawPath(edge, path);
            g.FillPath(fill, path);
        }
    }

    void HideOverlay() { if (shown) { ShowWindow(Handle, 0); shown = false; } }

    void Tick(object sender, EventArgs e) {
        if (game.HasExited) { Application.ExitThread(); return; }
        ReadHits();
        // The game was stopped or restarted: go back to waiting for it.
        if ((DateTime.UtcNow - lastSeen).TotalSeconds > 2) { HideOverlay(); Application.ExitThread(); return; }
        DateTime now = DateTime.UtcNow;
        popups.RemoveAll(delegate(Popup p) { return (now - p.Born).TotalSeconds >= Life; });
        if (popups.Count == 0) { HideOverlay(); return; }
        IntPtr w = GameWindow();
        int front; GetWindowThreadProcessId(GetForegroundWindow(), out front);
        Camera cam = ReadCamera();
        Rect rc;
        if (w == IntPtr.Zero || cam == null || front != game.Id || !GetClientRect(w, out rc) || rc.R < 320 || rc.B < 180) { HideOverlay(); return; }
        // Own the real Cemu viewport so fullscreen composition retains the overlay.
        if (ownerWindow != w) { SetOwnerWindow(Handle, -8, w); ownerWindow = w; shown = false; }
        // The picture is a centred 16:9 area. Ignore any black bars.
        int vw = Math.Min(rc.R, rc.B * 16 / 9), vh = Math.Min(rc.B, rc.R * 9 / 16);
        var origin = new Point((rc.R - vw) / 2, (rc.B - vh) / 2);
        ClientToScreen(w, ref origin);
        using (var img = new Bitmap(vw, vh, PixelFormat.Format32bppPArgb)) {
            using (var g = Graphics.FromImage(img)) {
                g.SmoothingMode = SmoothingMode.AntiAlias;
                foreach (Popup p in popups) {
                    double sx, sy, age = (now - p.Born).TotalSeconds;
                    if (!cam.Project(p.At, out sx, out sy)) continue;
                    double rise = 0.09 * (1 - Math.Pow(1 - age / Life, 2));
                    DrawPopup(g, p, (sx + p.Shift * 0.02) * vw, (sy - rise) * vh, age, vh * 0.05f);
                }
            }
            Present(img, origin);
        }
    }

    void Present(Bitmap img, Point at) {
        IntPtr screen = GetDC(IntPtr.Zero), dc = CreateCompatibleDC(screen);
        IntPtr bmp = img.GetHbitmap(Color.FromArgb(0)), old = SelectObject(dc, bmp);
        try {
            var zero = new Point(); Size size = img.Size; int blend = 0x01FF0000;
            bool rendered = UpdateLayeredWindow(Handle, screen, ref at, ref size, dc, ref zero, 0, ref blend, 2);
            if (rendered && !shown) shown = SetWindowPos(Handle, new IntPtr(-1), at.X, at.Y, size.Width, size.Height, 0x50);
        } finally { SelectObject(dc, old); DeleteObject(bmp); DeleteDC(dc); ReleaseDC(IntPtr.Zero, screen); }
    }

    Overlay(Process p, long memory, long at) {
        game = p; mem = memory; block = at;
        handle = OpenProcess(0x10, false, p.Id); // read only
        if (handle == IntPtr.Zero) throw new IOException("Cannot read Cemu's memory.");
        FormBorderStyle = FormBorderStyle.None; StartPosition = FormStartPosition.Manual; TopMost = true; ShowInTaskbar = false;
        timer.Interval = 15; timer.Tick += Tick; timer.Start();
    }
    protected override void SetVisibleCore(bool value) {
        if (!IsHandleCreated) CreateHandle();
        base.SetVisibleCore(false); // shown by Present when there is something to draw
    }
    protected override void Dispose(bool disposing) {
        if (disposing) { timer.Dispose(); if (handle != IntPtr.Zero) CloseHandle(handle); }
        base.Dispose(disposing);
    }

    static bool Marked(byte[] a) { return U(a, 0) == 0x444D474E && U(a, 4) == 0x4D483355 && U(a, 8) == 1; }

    static Overlay Attach(string folder, int expectedPid) {
        foreach (Process p in Process.GetProcesses()) {
            if (p.Id != expectedPid || !p.ProcessName.StartsWith("Cemu", StringComparison.OrdinalIgnoreCase)) continue;
            var folders = new List<string>();
            if (folder != null) folders.Add(folder);
            else {
                try {
                    string dir = Path.GetDirectoryName(p.MainModule.FileName);
                    folders.Add(Path.Combine(dir, "portable")); folders.Add(dir);
                } catch (System.ComponentModel.Win32Exception) { } catch (InvalidOperationException) { }
                folders.Add(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ApplicationData), "Cemu"));
            }
            foreach (string f in folders) {
                string file = Path.Combine(f, "log.txt"), log;
                if (!File.Exists(file)) continue;
                try {
                    using (var fs = new FileStream(file, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete))
                    using (var sr = new StreamReader(fs)) log = sr.ReadToEnd();
                } catch (IOException) { continue; }
                MatchCollection m = Regex.Matches(log, @"Init Wii U memory space \(base: 0x([0-9a-fA-F]+)");
                MatchCollection c = Regex.Matches(log, @"Applying patch group 'MH3U_DamageNumbers_US_v32' \(Codecave: ([0-9a-fA-F]+)-");
                if (m.Count == 0 || c.Count == 0) continue;
                long memory = Convert.ToInt64(m[m.Count - 1].Groups[1].Value, 16);
                long at = memory + Convert.ToInt64(c[c.Count - 1].Groups[1].Value, 16);
                IntPtr h = OpenProcess(0x10, false, p.Id);
                if (h == IntPtr.Zero) continue;
                byte[] head = Read(h, at, HeaderSize);
                CloseHandle(h);
                if (head != null && Marked(head)) return new Overlay(p, memory, at);
            }
        }
        return null;
    }

    static Process FindCemu(string exe) {
        foreach (Process p in Process.GetProcesses()) {
            if (!p.ProcessName.StartsWith("Cemu", StringComparison.OrdinalIgnoreCase)) continue;
            try {
                if (exe == null || string.Equals(p.MainModule.FileName, exe, StringComparison.OrdinalIgnoreCase)) return p;
            } catch (System.ComponentModel.Win32Exception) { } catch (InvalidOperationException) { }
        }
        return null;
    }

    static string Pick(string title, string filter) {
        using (var d = new OpenFileDialog()) {
            d.Title = title; d.Filter = filter;
            return d.ShowDialog() == DialogResult.OK ? d.FileName : null;
        }
    }

    static void MakeShortcut(string link, string icon) {
        Type type = Type.GetTypeFromProgID("WScript.Shell");
        object shell = Activator.CreateInstance(type);
        object s = type.InvokeMember("CreateShortcut", System.Reflection.BindingFlags.InvokeMethod, null, shell, new object[] { link });
        string exe = Application.ExecutablePath;
        foreach (var pair in new[] { new[] { "TargetPath", exe }, new[] { "WorkingDirectory", Path.GetDirectoryName(exe) }, new[] { "IconLocation", icon + ",0" } })
            s.GetType().InvokeMember(pair[0], System.Reflection.BindingFlags.SetProperty, null, s, new object[] { pair[1] });
        s.GetType().InvokeMember("Save", System.Reflection.BindingFlags.InvokeMethod, null, s, null);
    }

    // Line 1 is Cemu, line 2 is the game (may be empty: only open Cemu).
    static string[] SavedPaths() {
        string file = Path.Combine(Path.GetDirectoryName(Application.ExecutablePath), "DamageNumbers.txt");
        if (File.Exists(file)) {
            string[] saved = File.ReadAllLines(file);
            if (saved.Length > 0 && File.Exists(saved[0])) return new[] { saved[0], saved.Length > 1 ? saved[1] : "" };
        }
        string cemu = Pick("1 of 2: choose Cemu.exe", "Cemu|Cemu*.exe");
        if (cemu == null) return null;
        string rom = Pick("2 of 2: choose your MH3U game file, or Cancel to only open Cemu", "Wii U games|*.wux;*.wud;*.wua;*.rpx|All files|*.*") ?? "";
        File.WriteAllLines(file, new[] { cemu, rom });
        if (MessageBox.Show("Create a \"Play MH3U\" shortcut on your desktop?\n\nIt starts the game and the damage numbers together.", "MH3U Damage Numbers", MessageBoxButtons.YesNo) == DialogResult.Yes) {
            string link = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.DesktopDirectory), "Play MH3U.lnk");
            if (!File.Exists(link) || MessageBox.Show("Replace the existing \"Play MH3U\" shortcut?", "MH3U Damage Numbers", MessageBoxButtons.YesNo) == DialogResult.Yes) MakeShortcut(link, cemu);
        }
        return new[] { cemu, rom };
    }

    [STAThread] static void Main(string[] args) {
        SetProcessDPIAware();
        try {
            if (args.Length == 0 && FindCemu(null) == null) {
                string[] saved = SavedPaths();
                if (saved == null) return;
                args = new[] { "--launch", saved[0], saved[1] };
            }
            bool launch = args.Length >= 3 && args[0] == "--launch";
            bool attachOnly = args.Length == 3 && args[0] == "--attach";
            string folder = attachOnly ? args[2] : launch ? (args.Length > 3 ? args[3] : null) : (args.Length > 0 ? args[0] : null);
            string expectedExe = (launch || attachOnly) ? Path.GetFullPath(args[1]) : null;
            Process cemu = FindCemu(expectedExe);
            if (attachOnly && cemu == null) return;
            if (launch && cemu == null) {
                var start = new ProcessStartInfo(Path.GetFullPath(args[1]), args[2] == "" ? "" : "-g \"" + args[2] + "\"");
                start.UseShellExecute = false;
                start.WorkingDirectory = Path.GetDirectoryName(start.FileName);
                cemu = Process.Start(start);
            }
            bool first;
            using (var single = new Mutex(true, "Local\\MH3U_DamageNumbers", out first)) {
                if (!first) return;
                for (int i = 0; i < 180 && cemu == null; i++) { Thread.Sleep(1000); cemu = FindCemu(expectedExe); }
                if (cemu == null) throw new IOException("Cemu is not running.");
                while (!cemu.HasExited) {
                    // One thread per connection: a WinForms message loop cannot be
                    // started again on a thread after ExitThread has ended it.
                    Exception failure = null;
                    var session = new Thread(delegate() {
                        try { using (Overlay overlay = Attach(folder, cemu.Id)) if (overlay != null) Application.Run(overlay); }
                        catch (Exception e) { failure = e; }
                    });
                    session.SetApartmentState(ApartmentState.STA);
                    session.Start(); session.Join();
                    if (failure != null) throw failure;
                    cemu.WaitForExit(1000);
                }
            }
        } catch (Exception e) { MessageBox.Show(e.Message, "MH3U Damage Numbers"); }
    }
}
