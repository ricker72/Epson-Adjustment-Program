@echo off
REM INSTALAR_EpsonReset v2.4.0 - Instalador portable sin Inno (Win8/10/11 x64) - @Ricker
setlocal EnableDelayedExpansion
cd /d "%~dp0"
net session >nul 2>&1
if %errorlevel% neq 0 (powershell -Command "Start-Process '%~f0' -Verb RunAs" & exit /b 0)
set DEST=%ProgramFiles(x86)%\EpsonReset-L1210-L5290
if not defined ProgramFiles(x86) set DEST=%ProgramFiles%\EpsonReset-L1210-L5290
echo [*] Instalando en %DEST% ...
mkdir "%DEST%" 2>nul
copy /y "AdjProg_Win10_x64ready.exe" "%DEST%\" >nul
copy /y "AdjProg.exe" "%DEST%\" >nul
copy /y "apdadrv.dll" "%DEST%\" >nul
copy /y "StrGene.dll" "%DEST%\" >nul
copy /y "AdjProg_Modern_Launcher.ps1" "%DEST%\" >nul
copy /y "Doctor-USB.ps1" "%DEST%\" >nul
mkdir "%DEST%\scripts\runtime" 2>nul
copy /y "scripts\runtime\Doctor-USB.ps1" "%DEST%\scripts\runtime\" >nul
if errorlevel 1 (echo [ERROR] Falta scripts\runtime\Doctor-USB.ps1 en el paquete. & pause & exit /b 1)
copy /y "Doctor-USB.bat" "%DEST%\" >nul
mkdir "%DEST%\motor" 2>nul
mkdir "%DEST%\Motores\EWR" 2>nul
copy /y "scripts\runtime\Get-EWR.ps1" "%DEST%\scripts\runtime\" >nul
copy /y "scripts\runtime\Invoke-EWR.ps1" "%DEST%\scripts\runtime\" >nul
copy /y "scripts\runtime\Export-SupportBundle.ps1" "%DEST%\scripts\runtime\" >nul
copy /y "motor\EWR.json" "%DEST%\motor\" >nul
mkdir "%DEST%\maintenance" 2>nul
copy /y "scripts\runtime\Maintenance.ps1" "%DEST%\scripts\runtime\" >nul
copy /y "maintenance\schedule.json" "%DEST%\maintenance\" >nul
copy /y "Motores\EWR\LICENSE-EWR-Apache-2.0.txt" "%DEST%\Motores\EWR\" >nul
copy /y "EpsonReset-Menu.ps1" "%DEST%\" >nul
copy /y "EWR-Reset.bat" "%DEST%\" >nul
if exist "Motores\EWR\ewr.exe" (copy /y "Motores\EWR\ewr.exe" "%DEST%\Motores\EWR\" >nul & copy /y "Motores\EWR\database.json" "%DEST%\Motores\EWR\" >nul)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%DEST%' | Unblock-File -ErrorAction SilentlyContinue"
reg add "HKCU\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers" /v "%DEST%\AdjProg_Win10_x64ready.exe" /t REG_SZ /d "WIN7RTM HIGHDPIAWARE RUNASADMIN DISABLEDXMAXIMIZEDWINDOWEDMODE DISABLEFULLSCREENOPTIMIZATIONS DPIUNAWARE" /f >nul
reg add "HKCU\Software\EpsonReset" /v Version /t REG_SZ /d "2.4.0" /f >nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut('%ProgramData%\Microsoft\Windows\Start Menu\Programs\Epson Reset L1210-L5290.lnk'); $s.TargetPath='powershell.exe'; $s.Arguments='-NoProfile -ExecutionPolicy Bypass -File \"%DEST%\AdjProg_Modern_Launcher.ps1\"'; $s.WorkingDirectory='%DEST%'; $s.Save()"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$s=(New-Object -ComObject WScript.Shell).CreateShortcut('%USERPROFILE%\Desktop\Epson Reset L1210-L5290.lnk'); $s.TargetPath='powershell.exe'; $s.Arguments='-NoProfile -ExecutionPolicy Bypass -File \"%DEST%\AdjProg_Modern_Launcher.ps1\"'; $s.WorkingDirectory='%DEST%'; $s.Save()"
echo [OK] Instalado. Ejecuta Doctor-USB.bat y luego EWR-Reset.bat (menu con motor EWR abierto) o el acceso Epson Reset.
pause
