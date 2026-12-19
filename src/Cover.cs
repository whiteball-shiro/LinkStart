using System;
using System.Windows.Forms;
using System.Drawing;
using System.Threading;
using System.Diagnostics;
class Cover
{
    [STAThread]
    static void Main(string[] args)
    {
        try
        {
            if (Bridge.Disabled())
                return;
            bool test = args.Length > 0 && args[0] == "test";
            if (test)
                Bridge.prefix += "test.";
            bool first;
            using (var m = new Mutex(true, Bridge.prefix + "curtain", out first))
            {
                if (!first)
                    return;
                using (var done = new EventWaitHandle(false, EventResetMode.ManualReset, Bridge.prefix + "handoff"))
                {
                    using (var win = new Form())
                    {
                        win.FormBorderStyle = FormBorderStyle.None;
                        win.BackColor = Color.Black;
                        win.ShowInTaskbar = false;
                        win.StartPosition = FormStartPosition.Manual;
                        win.Bounds = test ? new Rectangle(-3000, -3000, 16, 16) : Screen.PrimaryScreen.Bounds;
                        win.TopMost = !test;
                        if (test)
                            win.Opacity = 0;
                        var timer = new System.Windows.Forms.Timer { Interval = 60 };
                        var ttl = Stopwatch.StartNew();
                        var unlocked = new Stopwatch();
                        int prev = -2;
                        Action<string> finish = reason =>
                        {
                            Bridge.Log(reason);
                            win.Close();
                        };
                        win.Shown += (s, e) =>
                        {
                            win.Refresh();
                            Bridge.Signal("ready");
                            Bridge.Log("shown test=" + test + " state=" + Bridge.State() + " " + win.Bounds);
                            timer.Start();
                        };
                        win.MouseDown += (s, e) => finish("mouse");
                        win.KeyDown += (s, e) =>
                        {
                            if (e.KeyCode == Keys.Escape)
                                finish("escape");
                        };
                        timer.Tick += (s, e) =>
                        {
                            if (done.WaitOne(0))
                            {
                                finish("handoff");
                                return;
                            }
                            if (ttl.ElapsedMilliseconds >= 90000 || Bridge.Disabled())
                            {
                                finish("limit or disabled");
                                return;
                            }
                            int state = Bridge.State();
                            if (state != prev)
                            {
                                Bridge.Log("session flag " + state);
                                prev = state;
                            }
                            if (state == 0)
                                unlocked.Reset();
                            else if (!unlocked.IsRunning)
                                unlocked.Start();
                            if (unlocked.ElapsedMilliseconds >= 4000)
                            {
                                finish("no player, release");
                                return;
                            }
                            if (!test && win.Bounds != Screen.PrimaryScreen.Bounds)
                                win.Bounds = Screen.PrimaryScreen.Bounds;
                        };
                        Application.Run(win);
                        timer.Dispose();
                    }
                }
            }
        }
        catch (Exception e)
        {
            Bridge.Log(e.Message);
        }
    }
}
