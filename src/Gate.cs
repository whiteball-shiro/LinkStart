using System;
using System.IO;
using System.Diagnostics;
using System.Threading;
class Gate
{
    static void Main(string[] args)
    {
        try
        {
            if (Bridge.Disabled())
                return;
            bool test = args.Length > 0 && args[0] == "test";
            if (test)
                return;
            var sw = Stopwatch.StartNew();
            using (var ok = new EventWaitHandle(false, EventResetMode.ManualReset, Bridge.prefix + "ready"))
            {
                var start = new ProcessStartInfo(
                    Path.Combine(Environment.SystemDirectory, "schtasks.exe"),
                    "/Run /TN LinkStart-Curtain-" + System.Security.Principal.WindowsIdentity.GetCurrent().User.Value) {
                    UseShellExecute = false, CreateNoWindow = true
                };
                using (var p = Process.Start(start))
                {
                    bool ready = ok.WaitOne((int)Math.Max(0, 1850 - sw.ElapsedMilliseconds));
                    Bridge.Log((test ? "test " : "") + (ready ? "ready " : "timeout ") + sw.ElapsedMilliseconds +
                               " ms");
                }
            }
        }
        catch (Exception e)
        {
            Bridge.Log(e.Message);
        }
    }
}
