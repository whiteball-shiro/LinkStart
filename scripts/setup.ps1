param([switch]$Remove,[switch]$Check)
$ErrorActionPreference='Stop'
$sid=[Security.Principal.WindowsIdentity]::GetCurrent().User.Value
$homeDir="$env:LOCALAPPDATA\LinkStart"
$video=Join-Path $PSScriptRoot '..\startup.mp4'
$flag="$homeDir\disabled.flag"
$marker="$homeDir\owner.txt"
$taskNames=@("LinkStart-Curtain-$sid","LinkStart-Unlock-$sid")
$service=New-Object -ComObject Schedule.Service
$service.Connect()
$root=$service.GetFolder('\')
function Invoke-PolicyChange([bool]$undo){
    $arguments='-NoProfile -File "'+$PSScriptRoot+'\policy.ps1" -ExpectedSid '+$sid
    if ($undo) {$arguments+=' -Remove'}
    $p=Start-Process "$PSHOME\powershell.exe" -Verb RunAs -ArgumentList $arguments -Wait -PassThru -WindowStyle Hidden
    if ($p.ExitCode) {throw 'Policy change refused. Check local policies and UAC.'}
    & gpupdate.exe /target:user /wait:10
    if ($LASTEXITCODE) {Write-Warning 'Policy refresh pending. Do not sign out until you verify policy.'}
}
function Register-AnimationTask($name,$file,$state,$limit){
    $t=$service.NewTask(0)
    $t.Principal.UserId=$sid
    $t.Principal.LogonType=3
    $t.Principal.RunLevel=0
    $t.Settings.DisallowStartIfOnBatteries=$false
    $t.Settings.StopIfGoingOnBatteries=$false
    $t.Settings.MultipleInstances=2
    $t.Settings.ExecutionTimeLimit=$limit
    $trigger=$t.Triggers.Create(11)
    $trigger.UserId=$sid
    $trigger.StateChange=$state
    $action=$t.Actions.Create(0)
    $action.Path="$homeDir\$file.exe"
    $null=$root.RegisterTaskDefinition($name,$t,2,$sid,$null,3)
}
function Remove-LocalFiles {
    foreach ($file in 'startup.mp4','Gate.exe','Curtain.exe','Player.exe','Gate.log','Curtain.log','Player.log','last.log','disabled.flag','owner.txt') {
        $path=Join-Path $homeDir $file
        if (Test-Path -LiteralPath $path) {Remove-Item -LiteralPath $path}
    }
    if (![IO.Directory]::GetFileSystemEntries($homeDir).Length) {[IO.Directory]::Delete($homeDir,$false)}
}
if ($Remove) {
    if (!(Test-Path -LiteralPath $marker) -or [IO.File]::ReadAllText($marker) -ne $sid) {throw 'No matching installation.'}
    [IO.File]::WriteAllText($flag,'off')
    $existing=@($root.GetTasks(1) | Where-Object {$_.Name -in $taskNames})
    foreach ($task in $existing) {
        $expected=if ($task.Name -eq $taskNames[0]) {'Curtain'} else {'Player'}
        if ($task.Definition.Actions.Count -ne 1 -or $task.Definition.Actions.Item(1).Path -ne "$homeDir\$expected.exe") {throw 'Task was modified. Check manually.'}
    }
    Invoke-PolicyChange $true
    foreach ($task in $existing) {
        if ($task.GetInstances(0).Count) {$task.Stop(0)}
        $root.DeleteTask($task.Name,0)
    }
    Remove-LocalFiles
    Write-Host 'Uninstalled. Your original video has not been touched.'
    return
}
if (![Environment]::Is64BitProcess -or $env:PROCESSOR_ARCHITECTURE -ne 'AMD64') {throw 'Use x64 Windows PowerShell.'}
$os=Get-CimInstance Win32_OperatingSystem
if ($os.ProductType -ne 1 -or [int]$os.BuildNumber -lt 22000 -or $os.Caption -match 'Home|Core' -or (Get-CimInstance Win32_ComputerSystem).PartOfDomain) {throw 'Requires unmanaged Windows 11 Pro or higher.'}
if ((Get-ItemPropertyValue 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' EditionID) -notmatch '^(Professional|Enterprise|Education)') {throw 'Unsupported Windows edition'}
if (Test-Path -LiteralPath $homeDir) {throw 'Installation directory exists. No overwrite.'}
if ($root.GetTasks(1) | Where-Object {$_.Name -in $taskNames}) {throw 'Existing scheduled tasks'}
if ((Test-Path "$env:windir\System32\GroupPolicyUsers\$sid") -or (Test-Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Group Policy\Scripts\Logon\0')) {throw 'Existing user policy or login script. No changes.'}
foreach ($hive in 'HKCU:','HKLM:') {
    if ($null -ne (Get-ItemPropertyValue "$hive\Software\Microsoft\Windows\CurrentVersion\Policies\System" RunLogonScriptSync -ErrorAction SilentlyContinue)) {throw 'Existing sync policy'}
}
if ($Check) {Write-Host 'Preflight passed. No changes.';return}
if (!(Test-Path -LiteralPath $video -PathType Leaf)) {throw 'Place startup.mp4 next to Install.cmd.'}
$null=New-Item -ItemType Directory -Path $homeDir
$created=@()
$policyStarted=$false
try {
    [IO.File]::WriteAllText($marker,$sid)
    [IO.File]::WriteAllText($flag,'off')
    & "$PSScriptRoot\build.ps1" -Destination $homeDir
    Copy-Item -LiteralPath $video -Destination "$homeDir\startup.mp4"
    $probe=Start-Process "$homeDir\Player.exe" -ArgumentList test -WindowStyle Hidden -PassThru
    if (!$probe.WaitForExit(12000)) {$probe.Kill();$probe.WaitForExit();throw 'Video check timed out'}
    if ($probe.ExitCode -or !(Select-String -LiteralPath "$homeDir\last.log" -SimpleMatch 'test playback OK' -Quiet)) {throw 'Cannot play this video.'}
    Register-AnimationTask $taskNames[0] Curtain 7 PT1M40S
    $created+=$taskNames[0]
    Register-AnimationTask $taskNames[1] Player 8 PT30S
    $created+=$taskNames[1]
    $policyStarted=$true
    Invoke-PolicyChange $false
    $path=Get-ItemPropertyValue 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Group Policy\Scripts\Logon\0\0' Script
    if ($path -ne "$homeDir\Gate.exe") {throw 'Logon script not verified'}
    Remove-Item -LiteralPath $flag
    Write-Host 'Installed. Test at your next normal sign-in.'
} catch {
    foreach ($name in $created) {$root.DeleteTask($name,0)}
    if (!$policyStarted -or !(Test-Path "$env:windir\System32\GroupPolicyUsers\$sid")) {Remove-LocalFiles}
    else {Write-Warning 'Left disabled. Run Uninstall.cmd before retrying.'}
    throw
}
