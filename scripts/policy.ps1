# Only this local policy operation needs elevation. Do not run the player elevated.
param([Parameter(Mandatory)][string]$ExpectedSid,[switch]$Remove)
$ErrorActionPreference='Stop'
$identity=[Security.Principal.WindowsIdentity]::GetCurrent()
if ($identity.User.Value -ne $ExpectedSid -or
    !([Security.Principal.WindowsPrincipal]$identity).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Approve UAC with the same local account.'
}
if ((Get-CimInstance Win32_ComputerSystem).PartOfDomain) {throw 'Domain-managed computer'}
$base="$env:windir\System32\GroupPolicyUsers\$ExpectedSid"
$gp="$base\gpt.ini"
$ini="$base\User\Scripts\scripts.ini"
$exe="$env:LOCALAPPDATA\LinkStart\Gate.exe"
$key='HKCU:\Software\Microsoft\Windows\CurrentVersion\Policies\System'
$prop='RunLogonScriptSync'
$spec="[Logon]`r`n0CmdLine=$exe`r`n0Parameters=`r`n"
$info="[General]`r`ngPCUserExtensionNames=[{42B5FAAE-6536-11D2-AE5A-0000F87571E3}{40B66650-4972-11D1-A7CA-0000F87571E3}]`r`nVersion=65536`r`n"
if ($Remove) {
    if (!(Test-Path -LiteralPath $base)) {return}
    if ([IO.File]::ReadAllText($ini) -cne $spec -or [IO.File]::ReadAllText($gp) -cne $info) {
        throw 'Policy was edited. Refusing to remove it.'
    }
    if ((Get-ItemPropertyValue $key $prop -ErrorAction SilentlyContinue) -eq 1) {Remove-ItemProperty $key $prop}
    Remove-Item -LiteralPath $ini,$gp
    foreach ($dir in "$base\User\Scripts\Logon","$base\User\Scripts","$base\User",$base) {
        if ([IO.Directory]::Exists($dir) -and ![IO.Directory]::GetFileSystemEntries($dir).Length) {
            [IO.Directory]::Delete($dir,$false)
        }
    }
    return
}
if ((Test-Path -LiteralPath $base) -or !(Test-Path -LiteralPath $exe)) {throw 'Existing policy or missing Gate'}
foreach ($hive in 'HKCU:','HKLM:') {
    if ($null -ne (Get-ItemPropertyValue "$hive\Software\Microsoft\Windows\CurrentVersion\Policies\System" $prop -ErrorAction SilentlyContinue)) {throw 'Existing sync policy'}
}
if (Test-Path 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Group Policy\Scripts\Logon\0') {throw 'Existing logon scripts'}
$null=New-Item -ItemType Directory -Path "$base\User\Scripts\Logon"
try {
    [IO.File]::WriteAllText($ini,$spec,[Text.Encoding]::Unicode)
    [IO.File]::WriteAllText($gp,$info,[Text.Encoding]::ASCII)
    if (!(Test-Path $key)) {New-Item $key | Out-Null}
    New-ItemProperty $key $prop -PropertyType DWord -Value 1 | Out-Null
} catch {
    foreach ($path in $ini,$gp) {if (Test-Path -LiteralPath $path) {Remove-Item -LiteralPath $path}}
    foreach ($dir in "$base\User\Scripts\Logon","$base\User\Scripts","$base\User",$base) {
        if ([IO.Directory]::Exists($dir) -and ![IO.Directory]::GetFileSystemEntries($dir).Length) {[IO.Directory]::Delete($dir,$false)}
    }
    throw
}
