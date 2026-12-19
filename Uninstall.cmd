@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -File "%~dp0scripts\setup.ps1" -Remove
if errorlevel 1 (pause & exit /b 1)
pause
