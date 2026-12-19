# Working with LinkStart

1. Read the deployment scripts and recovery guide. Ask for the local MP4 path if missing. Keep media, account identifiers and logs local.
2. Run `powershell.exe -NoProfile -File scripts\setup.ps1 -Check` from the repository root in normal x64 Windows PowerShell. Check for managed policies, existing scripts, conflicting tasks and an existing installation. Stop on conflict.
3. Explain the two tasks, user policy change, UAC and recovery. Obtain authorization for installation. Use a copy of the supplied file as startup.mp4. Never replace an unrelated file. Run Install.cmd normally. Only the policy helper requires elevation.
4. Verify the active script points to Gate.exe and both tasks reference the installed binaries. Report separately what was tested locally and what still needs a real sign-in.
5. Do not lock, sign out, reboot or change credentials, automatic sign-in, Explorer shell, boot or encryption settings. Use Uninstall.cmd for removal. Preserve any changed or unrelated policy. Never publish logs or footage without permission.
