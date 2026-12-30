@echo off
setlocal
cd /d "%~dp0"
if exist "..\..\bot-libs\discord" set "PYTHONPATH=%~dp0..\..\bot-libs"
python -B universe_bot.py
pause
