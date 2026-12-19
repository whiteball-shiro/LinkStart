# The one-second flash · 消失的一秒

### 1 · Start at unlock

Starting playback at unlock worked, but exposed the desktop for about a second. A faster player could shorten that interval without controlling which window appeared first.

第一版把播放器放在解锁之后启动，桌面先露出了约一秒。就算播放器瞬间启动，假如系统先画出桌面，还是会闪一下。

### 2 · Prepare early

The player started while locked and was frozen when the user returned. An accessible desktop was an unreliable proxy for a real unlock.

第二版提前准备，却在锁屏时就播出了声音，解锁后看到的画面已经卡住。程序能访问桌面，不代表屏幕前的人已经通过验证。

### 3 · Order the startup

The cover reported ready 39 ms before Explorer started. The unlock notification followed roughly ten seconds later. The first version handled playback that time. The third version never logged media opening. The logs did not establish exactly why it exited.

第三版改用同步登录脚本。黑幕比 Explorer 早 39 毫秒报告就绪，约十秒后系统才发出解锁通知。那次实际接手播放的是第一版。第三版为何提前退出，日志不足以定论。

### 4 · Separate the jobs

A black form waits without loading video. A separate unlock task plays it. In one run the player logged its first render, followed by the curtain handoff 24 ms later. These are application timestamps, not a display latency measurement. The owner reported no visible desktop flash on the test laptop.

第四版让黑幕完全不接触视频，播放只由解锁任务触发。一次实测中，播放器报告完成绘制后 24 毫秒，黑幕记录了交接。这个数字是两条日志的时间差。最终判断仍来自屏幕前的观察，测试机上已看不到那一闪而过的桌面。
