# EpsonReset-Menu.ps1 - console menu (Windows PowerShell 5.1+). Same safety gates as Invoke-EWR.ps1.
[CmdletBinding()]
param([ValidateSet('es', 'en')][string]$Lang = 'es')
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$rt = Join-Path (Join-Path $here 'scripts') 'runtime'

$T = @{
  es = @{ title='EPSON RESET - Menu (motor EWR de codigo abierto + AdjProg clasico)'; pick='Elija una opcion'; bad='Opcion no valida.'; press='Presione Enter para volver al menu';
          m1='Doctor USB (diagnostico del puerto)'; m2='Detectar impresoras Epson'; m3='Estado y contadores (solo lectura)'; m4='Simulacro de reinicio (no escribe)';
          m5='REINICIAR contador de almohadilla (con respaldo)'; m6='Buscar mi modelo en la base de datos (~1450)'; m7='Instalar / verificar motor EWR';
          m8='Abrir panel clasico AdjProg (L1210-L5290)'; m9='Generar paquete de soporte'; m10='Restaurar desde un respaldo'; m11='Mantenimiento: recordatorios y registro'; m0='Salir';
          model='Modelo (Enter = el que informe la impresora)'; q='Texto a buscar (ej. L3250, XP-, ET-)'; rf='Ruta del respaldo o dump';
          rec='Registrar tarea hecha (pad_check, head_alignment, nozzle_check, feed_rollers, adf_rollers, all; Enter = omitir)'; pg='Contador actual de paginas del panel (Enter = omitir)' }
  en = @{ title='EPSON RESET - Menu (open-source EWR engine + classic AdjProg)'; pick='Choose an option'; bad='Invalid option.'; press='Press Enter to return to the menu';
          m1='Doctor USB (port diagnostics)'; m2='Detect Epson printers'; m3='Status and counters (read-only)'; m4='Reset dry-run (writes nothing)';
          m5='RESET waste-pad counter (with backup)'; m6='Find my model in the database (~1450)'; m7='Install / verify EWR engine';
          m8='Open classic AdjProg panel (L1210-L5290)'; m9='Create support bundle'; m10='Restore from a backup'; m11='Maintenance: reminders and log'; m0='Exit';
          model='Model (Enter = the one the printer reports)'; q='Text to search (e.g. L3250, XP-, ET-)'; rf='Path of the backup or dump';
          rec='Log a finished task (pad_check, head_alignment, nozzle_check, feed_rollers, adf_rollers, all; Enter = skip)'; pg='Current page counter from the panel (Enter = skip)' }
}[$Lang]

function Run-Ewr([hashtable]$P) {
    $p = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', (Join-Path $rt 'Invoke-EWR.ps1'))
    foreach ($k in $P.Keys) { if ($P[$k]) { $p += @("-$k", [string]$P[$k]) } }
    & powershell @p
}
function Ask-Model { $m = Read-Host $T.model; return $m }

while ($true) {
    Clear-Host
    Write-Host $T.title -ForegroundColor Cyan
    Write-Host ''
    Write-Host " 1) $($T.m1)"; Write-Host " 2) $($T.m2)"; Write-Host " 3) $($T.m3)"; Write-Host " 4) $($T.m4)"
    Write-Host " 5) $($T.m5)"; Write-Host " 6) $($T.m6)"; Write-Host " 7) $($T.m7)"; Write-Host " 8) $($T.m8)"
    Write-Host " 9) $($T.m9)"; Write-Host "10) $($T.m10)"; Write-Host "11) $($T.m11)"; Write-Host " 0) $($T.m0)"
    Write-Host ''
    $c = Read-Host $T.pick
    switch ($c) {
        '1'  { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $rt 'Doctor-USB.ps1') }
        '2'  { Run-Ewr @{ Action = 'Detect' } }
        '3'  { Run-Ewr @{ Action = 'Status'; Model = (Ask-Model) } }
        '4'  { Run-Ewr @{ Action = 'DryRun'; Model = (Ask-Model) } }
        '5'  { Run-Ewr @{ Action = 'Reset'; Model = (Ask-Model) } }
        '6'  { Run-Ewr @{ Action = 'Models'; Query = (Read-Host $T.q) } }
        '7'  { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $rt 'Get-EWR.ps1') }
        '8'  { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $here 'AdjProg_Modern_Launcher.ps1') }
        '9'  { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $rt 'Export-SupportBundle.ps1') }
        '10' { Run-Ewr @{ Action = 'Restore'; RestoreFile = (Read-Host $T.rf); Model = (Ask-Model) } }
        '11' { & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $rt 'Maintenance.ps1') -Lang $Lang
               $r = Read-Host $T.rec
               if ($r) { $pg = Read-Host $T.pg; $a = @('-NoProfile','-ExecutionPolicy','Bypass','-File',(Join-Path $rt 'Maintenance.ps1'),'-Action','Record','-Task',$r)
                         if ($pg -match '^\d+$') { $a += @('-Pages',$pg) }; & powershell @a } }
        '0'  { return }
        default { Write-Host $T.bad -ForegroundColor Yellow }
    }
    [void](Read-Host $T.press)
}
