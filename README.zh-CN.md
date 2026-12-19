# LinkStart

[English](README.md) · [技术原理](docs/architecture.md) · [四次实机迭代](docs/development-story.md) · [故障恢复](docs/troubleshooting.md)

想让电脑在登录时说一句「Link Start！」，最难处理的是播放器出现前一闪而过的桌面。

LinkStart 提前准备全屏黑幕，让 Windows 在后台加载桌面。收到解锁事件后，播放器在当前主屏打开你自己的短片。等播放窗口完成首次绘制，黑幕才撤走。点击鼠标或按 Esc 可以跳过。

**v0.1.0 测试版**。第四版原型在一台 Windows 11 专业工作站版笔记本上实测成功。公开版已验证编译、静音播放和已有策略冲突保护，尚未在全新账户上完整测试安装与卸载。建议先在虚拟机或备用账户上试用。若登录时没有单独的解锁事件，动画可能跳过。不同机器也可能仍有桌面闪现。

## 快速开始

1. [下载源码压缩包](https://github.com/whiteball-shiro/LinkStart/archive/refs/tags/v0.1.0-beta.zip)，查看脚本并解压。适用于非组织管理的 x64 Windows 11 专业版、企业版或教育版，需要本地管理员账户、Windows PowerShell 5.1 和 .NET Framework 4.8。
2. 自备一段建议 5–20 秒的 H.264/AAC 视频，命名为 **startup.mp4**，放在 **Install.cmd** 旁边。
3. 普通双击 **Install.cmd**，写入本账户的登录策略时用同一账户确认 UAC。下次正常开机时体验。Win + L 只能测试锁屏解锁这条路径。

安装器会在本机编译、试播，将运行文件和视频副本放入 `%LOCALAPPDATA%\LinkStart`，注册两个计划任务和同步登录脚本，刷新用户策略。已有独立用户组策略或登录脚本时会停止。默认桌面外壳仍为 Explorer。**同步策略可能延长登录时间**，安装前请先阅读[恢复指南](docs/troubleshooting.md)。

保留解压目录和原视频。卸载时运行同一版本的 **Uninstall.cmd**。临时停用可在运行目录创建空文件 `disabled.flag`，删除该标记后恢复。

## 让 AI Agent 部署

> 请阅读 https://github.com/whiteball-shiro/LinkStart 及 AGENTS.md。我的视频位于【本机路径】。先检查兼容性和已有登录策略，说明改动及恢复方案，再部署。保留 Windows 身份验证，不要自动锁屏、注销或重启。

[仅编译和试播](docs/architecture.md#local-test) · [MIT 许可证](LICENSE)
