# LinkStart

[简体中文](README.zh-CN.md) · [How it works](docs/architecture.md) · [Four iterations](docs/development-story.md) · [Recovery](docs/troubleshooting.md)

Play a short film as you unlock Windows. A black window covers the desktop while Explorer starts. When Windows reports an unlock, the player draws its window and signals the cover to step aside. Click or press Esc to skip.

The project began with a simple wish to hear “Link Start!” when signing in. The difficult part was hiding the desktop for the split second before the movie appeared.

**v0.1.0 beta** · The original design worked on one Windows 11 Pro for Workstations laptop. The public build passed compilation, muted playback and a policy conflict check. A clean install and uninstall still need testing. Try a VM or spare account first. You may see the desktop or miss playback if Windows signs in without a separate unlock event.

## Quick start

1. [Download the beta ZIP](https://github.com/whiteball-shiro/LinkStart/archive/refs/tags/v0.1.0-beta.zip), inspect the scripts and extract the folder. Use an unmanaged x64 Windows 11 Pro, Enterprise or Education PC with Windows PowerShell 5.1, .NET Framework 4.8 and a local administrator account.
2. Put your own H.264/AAC video named **startup.mp4** beside **Install.cmd**. Aim for 5–20 seconds.
3. Double-click **Install.cmd** normally. Approve the policy change with the same account. Test at the next normal sign-in. Win + L tests only lock and unlock.

Setup builds locally, checks playback and copies the runtime and video to `%LOCALAPPDATA%\LinkStart`. It registers two user tasks and a synchronous logon script, then refreshes user policy. It refuses existing user-specific local policy or logon scripts. Explorer remains the shell. **Policy changes can delay sign-in.** Read [recovery instructions](docs/troubleshooting.md) before installing.

Keep the extracted folder. Run **Uninstall.cmd** from that release to remove. To pause, create an empty `disabled.flag` in the runtime directory. Remove the flag to resume.

## Deploy with an agent

> Read https://github.com/whiteball-shiro/LinkStart and AGENTS.md. Check compatibility and policy conflicts before deploying my video from [local path]. Explain changes and recovery first. Keep Windows authentication. Do not restart, lock or sign me out.

[Build and test without installation](docs/architecture.md#local-test) · [MIT license](LICENSE)
