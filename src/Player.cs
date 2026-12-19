using System;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media;
using System.Windows.Input;
using System.Windows.Threading;
using System.Threading;
using Microsoft.Win32;
class Player
{
    static string dir = AppDomain.CurrentDomain.BaseDirectory;
    static void Log(string s)
    {
        try
        {
            File.AppendAllText(Path.Combine(dir, "last.log"), DateTime.Now + " " + s + "\r\n");
        }
        catch
        {
        }
    }
    [STAThread]
    static void Main(string[] args)
    {
        bool only;
        using (var m = new Mutex(true, @"Local\LinkStart.Public.Playback", out only))
        {
            if (!only)
                return;
            bool test = args.Length > 0 && args[0] == "test";
            if (test)
            {
                Bridge.prefix += "test.";
                Environment.ExitCode = 2;
            }
            if (!test && (Bridge.Disabled() || Bridge.State() != 1))
            {
                Bridge.Log("locked, skipped");
                return;
            }
            bool sent = false;
            var file = Path.GetFullPath(Path.Combine(dir, @"startup.mp4"));
            if (!File.Exists(file))
                return;
            var app = new Application();
            var media = new MediaElement { LoadedBehavior = MediaState.Manual, Stretch = Stretch.Uniform, Volume = .65,
                                           IsMuted = test };
            var win = new Window { WindowStyle = WindowStyle.None,
                                   ResizeMode = ResizeMode.NoResize,
                                   Background = Brushes.Black,
                                   ShowInTaskbar = false,
                                   Topmost = !test,
                                   ShowActivated = !test,
                                   Cursor = Cursors.None,
                                   Content = media,
                                   WindowStartupLocation = WindowStartupLocation.Manual,
                                   Left = 0,
                                   Top = 0,
                                   Width = SystemParameters.PrimaryScreenWidth,
                                   Height = SystemParameters.PrimaryScreenHeight };
            if (test)
            {
                win.Opacity = 0;
                win.Width = 32;
                win.Height = 18;
            }
            var timer = new DispatcherTimer { Interval = TimeSpan.FromMilliseconds(150) };
            var start = DateTime.UtcNow;
            timer.Tick += (s, e) =>
            {
                if (test && media.Position.TotalSeconds > 1)
                {
                    Log("test playback OK " + media.Position);
                    Environment.ExitCode = 0;
                    win.Close();
                }
                else if ((DateTime.UtcNow - start).TotalSeconds > 25)
                    win.Close();
            };
            win.ContentRendered += (s, e) =>
            {
                if (!sent)
                {
                    sent = true;
                    Bridge.Signal("handoff");
                    Bridge.Log("rendered test=" + test);
                }
            };
            SystemEvents.SessionSwitch += (s, e) =>
            {
                if (e.Reason == SessionSwitchReason.SessionLock)
                    win.Dispatcher.BeginInvoke(new Action(() => win.Close()));
            };
            win.Loaded += (s, e) =>
            {
                if (!test)
                {
                    win.WindowState = WindowState.Maximized;
                    win.Activate();
                }
                media.Source = new Uri(file);
                media.Play();
                timer.Start();
            };
            win.KeyDown += (s, e) =>
            {
                if (e.Key == Key.Escape)
                    win.Close();
            };
            win.MouseDown += (s, e) => win.Close();
            media.MediaOpened += (s, e) => Log("opened " + media.NaturalVideoWidth + "x" + media.NaturalVideoHeight);
            media.MediaEnded += (s, e) =>
            {
                Log("ended");
                win.Close();
            };
            media.MediaFailed += (s, e) =>
            {
                Log("error " + e.ErrorException.Message);
                win.Close();
            };
            win.Closed += (s, e) =>
            {
                timer.Stop();
                media.Close();
            };
            app.Run(win);
        }
    }
}
