@echo off
REM Epson Reset - Doctor USB (wrapper -> scripts\runtime)
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\runtime\Doctor-USB.ps1" %*
pause
