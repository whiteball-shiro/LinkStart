# Recovery · 故障恢复

**Black screen** — Click or press Esc. The curtain normally closes about four seconds after detecting an unlocked session without a player. If necessary use Ctrl+Alt+Delete → Task Manager, check the executable path, and end only Curtain.exe or Player.exe under your LocalAppData\LinkStart.

**Pause** — Create an empty file named `disabled.flag` under `%LOCALAPPDATA%\LinkStart`. Check that Windows did not add .txt. The next invocation will skip playback. This does not remove the policy.

**Uninstall** — Keep the original extracted package. Close playback and run Uninstall.cmd from that release with the installing account. The helper checks the two per-user policy files before removing them. If they changed, stop and inspect the conflict with an administrator. Do not delete the installed directory first. If unable to sign in, use another administrator account or Windows recovery options to disable the affected user's two LinkStart tasks and create the pause flag.

**Missing animation** — Look for Gate.log, Curtain.log, Player.log and last.log in the installed folder. Check for a separate unlock event, a late or disabled task, a missing codec, or an existing policy. A timed-out cover can expose the desktop. If downloaded scripts are blocked, review the source and local script policy. Do not disable security controls to force installation.

---

**黑屏**时先点击或按 Esc。仍无响应可用 Ctrl+Alt+Delete 打开任务管理器，确认路径后只结束运行目录内的 Curtain.exe 或 Player.exe。请勿结束 Explorer。

**暂停**可在 `%LOCALAPPDATA%\LinkStart` 下创建 `disabled.flag`，确认没有多出 .txt。这个标记不会移除登录策略。

**卸载**请关闭正在播放的视频，用安装时的账户运行原解压目录里的 Uninstall.cmd。策略文件若被改动，卸载器会拒绝覆盖，需人工核对。不要先删运行目录。若无法登录，可通过其他管理员账户或 Windows 恢复选项排查，在受影响账户的运行目录放入停用标记，停用其两项 LinkStart 任务。不要清空系统组策略。

**未播放**时可查看运行目录的 Gate.log、Curtain.log、Player.log 和 last.log。检查本次是否单独产生解锁事件、任务是否运行、视频能否解码。如脚本被阻止，请核对本地策略，不要关闭安全防护。
