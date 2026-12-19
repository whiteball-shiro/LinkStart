# Architecture · 技术原理

```mermaid
sequenceDiagram
    participant W as Windows
    participant G as Gate
    participant C as Curtain
    participant P as Player
    W->>G: Synchronous logon script
    G->>C: Request scheduled task
    C-->>G: ready
    G-->>W: Return so Explorer can start
    W->>P: SessionUnlock
    P-->>C: handoff after ContentRendered
    C->>C: Close
    P->>P: Play until end or skip
```

[Gate](../src/Gate.cs) requests a task and budgets 1,850 ms for the readiness signal. That limit applies to the wait, not all of Windows policy processing. [Curtain](../src/Cover.cs) also starts on SessionLock. It paints a black form without loading media. It closes after about four seconds without a player on an unlocked desktop, or after 90 seconds overall.

[Player](../src/Player.cs) checks the session flag on SessionUnlock. ContentRendered means WPF rendered a window. Decoding may still be in progress. A black lead-in helps hide this latency. Playback has a 25-second timer. Task Scheduler applies separate 100 and 30 second limits to Curtain and Player.

两个信号都在当前 Windows 会话中传递。登录控制器等黑幕就绪，黑幕等播放窗口就绪。只有解锁任务负责起播。普通登录若没有产生解锁事件，黑幕会超时退出。长时间停留在锁屏界面也可能超过黑幕时限。建议在视频开头留半秒黑场，给解码器一点准备时间。

## Local test

From the repository root in Windows PowerShell, with your own startup.mp4 present:

```powershell
powershell.exe -NoProfile -File scripts\build.ps1
Copy-Item startup.mp4 build\startup.mp4
Start-Process .\build\Player.exe -ArgumentList test -WindowStyle Hidden -Wait
Get-Content build\last.log
```

Look for `test playback OK`. This does not register tasks or change policy. 这项测试只检查解码，不能验证桌面交接。

Microsoft documentation · [Synchronous scripts](https://learn.microsoft.com/windows/client-management/mdm/policy-csp-admx-scripts) · [Session triggers](https://learn.microsoft.com/windows/win32/taskschd/sessionstatechangetrigger-statechange) · [Automatic restart sign-on](https://learn.microsoft.com/windows-server/identity/ad-ds/manage/component-updates/winlogon-automatic-restart-sign-on--arso-)
