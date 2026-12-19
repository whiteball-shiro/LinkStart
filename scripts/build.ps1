param([string]$Destination = (Join-Path $PSScriptRoot '..\build'))
$ErrorActionPreference = 'Stop'
$framework = "$env:windir\Microsoft.NET\Framework64\v4.0.30319"
$compiler = "$framework\csc.exe"
$src = Join-Path $PSScriptRoot '..\src'
if (!(Test-Path $compiler)) {throw 'Install .NET Framework 4.8 first.'}
[IO.Directory]::CreateDirectory($Destination) | Out-Null
function Build-Component($name,$file,$refs) {
    & $compiler /nologo /target:winexe /platform:x64 "/out:$Destination\$name.exe" @refs "$src\Bridge.cs" "$src\$file.cs"
    if ($LASTEXITCODE) {throw "Compilation failed for $name"}
}
Build-Component Gate Gate @()
Build-Component Curtain Cover @('/r:System.Drawing.dll','/r:System.Windows.Forms.dll')
Build-Component Player Player @("/r:$framework\WPF\PresentationCore.dll","/r:$framework\WPF\PresentationFramework.dll","/r:$framework\WPF\WindowsBase.dll",'/r:System.Xaml.dll','/r:System.Windows.Forms.dll')
