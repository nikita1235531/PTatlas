@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -File "%~dp0deploy-windows.ps1"
pause
