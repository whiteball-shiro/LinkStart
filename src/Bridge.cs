using System;
using System.IO;
using System.Diagnostics;
using System.Threading;
using System.Runtime.InteropServices;
static class Bridge
{
    public static string dir = AppDomain.CurrentDomain.BaseDirectory;
    public static string prefix = @"Local\LinkStart.Public.";
    public static bool Disabled()
    {
        return File.Exists(Path.Combine(dir, "disabled.flag")) || File.Exists(Path.Combine(dir, "no-curtain.flag"));
    }
    public static void Log(string s)
    {
        try
        {
            File.AppendAllText(Path.Combine(dir, Process.GetCurrentProcess().ProcessName + ".log"),
                               DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss.fff") + " " + s + Environment.NewLine);
        }
        catch
        {
        }
    }
    public static void Signal(string name)
    {
        try
        {
            using (var e = EventWaitHandle.OpenExisting(prefix + name)) e.Set();
        }
        catch
        {
        }
    }
    [DllImport("wtsapi32.dll")]
    static extern bool WTSQuerySessionInformation(IntPtr server, int session, int info, out IntPtr p, out int len);
    [DllImport("wtsapi32.dll")]
    static extern void WTSFreeMemory(IntPtr p);
    // WTSINFOEX_LEVEL1, x64. Only used for releasing the cover, never to start media.
    public static int State()
    {
        IntPtr p;
        int n;
        if (!WTSQuerySessionInformation(IntPtr.Zero, -1, 25, out p, out n))
            return -1;
        try
        {
            return n >= 20 && Marshal.ReadInt32(p) == 1 &&
                           Marshal.ReadInt32(p, 8) == Process.GetCurrentProcess().SessionId
                       ? Marshal.ReadInt32(p, 16)
                       : -1;
        }
        finally
        {
            WTSFreeMemory(p);
        }
    }
}
