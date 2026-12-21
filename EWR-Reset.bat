@echo off
title EPSON Reset - Menu (EWR + AdjProg)
cd /d "%~dp0"
if not exist "Motores\EWR\ewr.exe" (
  echo [*] Primera vez: instalando y verificando el motor EWR...
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\runtime\Get-EWR.ps1"
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0EpsonReset-Menu.ps1" %*
