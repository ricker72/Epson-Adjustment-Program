# Invoke-EWR.ps1 - safe wrapper around the EWR engine (Windows PowerShell 5.1+).
# Every write goes through: integrity check -> read-only dry-run -> typed confirmation -> EWR gates + backup + read-back.
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('Detect', 'Status', 'Info', 'DryRun', 'Reset', 'Restore', 'Dump', 'Models')]
    [string]$Action,
    [string]$Model,
    [string]$Ip,
    [string]$RestoreFile,
    [string]$Query,
    [switch]$SkipHashCheck,
    [switch]$AssumeTyped   # test hook: skip the interactive RESET prompt (never used by menus)
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$ewrDir = Join-Path (Join-Path $root 'Motores') 'EWR'
$ewr = Join-Path $ewrDir 'ewr.exe'
$db = Join-Path $ewrDir 'database.json'
$manifestPath = Join-Path (Join-Path $root 'motor') 'EWR.json'
$logDir = Join-Path $root 'logs'

function Fail([string]$msg, [int]$code = 1) { Write-Host "[ERROR] $msg" -ForegroundColor Red; exit $code }

# ---- Models: pure database search, needs no printer and no ewr.exe ----
if ($Action -eq 'Models') {
    if (-not (Test-Path -LiteralPath $db)) { Fail 'Falta database.json. Ejecute scripts\runtime\Get-EWR.ps1 primero.' }
    $data = Get-Content -LiteralPath $db -Raw | ConvertFrom-Json
    $names = @($data.models.PSObject.Properties.Name) + @($data.keyless_models.PSObject.Properties.Name)
    if ($Query) { $names = $names | Where-Object { $_ -like "*$Query*" } }
    $names = $names | Sort-Object -Unique
    Write-Host ("Modelos en la base de datos: {0}" -f @($names).Count) -ForegroundColor Cyan
    $names | ForEach-Object { Write-Host "  $_" }
    exit 0
}

if (-not (Test-Path -LiteralPath $ewr)) { Fail 'EWR no esta instalado. Ejecute: powershell -File scripts\runtime\Get-EWR.ps1' }
if (-not $SkipHashCheck) {
    $m = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
    $h = (Get-FileHash -LiteralPath $ewr -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($h -ne $m.files.'ewr.exe') { Fail 'ewr.exe no coincide con el hash fijado en motor/EWR.json (archivo modificado o version distinta). Use Get-EWR.ps1 -Force, o -SkipHashCheck bajo su responsabilidad.' }
}

function Build-Args([string[]]$Base) {
    $a = @($Base)
    if ($Model) { $a += @('--model', $Model) }
    if ($Ip) { $a += @('--ip', $Ip) }
    return ,$a
}

function Invoke-Ewr([string[]]$EwrArgs, [string]$Tag) {
    New-Item -ItemType Directory -Force -Path $logDir | Out-Null
    $log = Join-Path $logDir ('ewr-{0}-{1}.log' -f $Tag, (Get-Date -Format 'yyyyMMdd-HHmmss'))
    Push-Location $ewrDir   # backups\ and ewr_trace.log land next to the engine
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'   # PS 5.1 turns native stderr into terminating errors under 'Stop'
    try {
        & $ewr @EwrArgs 2>&1 | Tee-Object -FilePath $log | Out-Host
        $code = $LASTEXITCODE
    } finally { $ErrorActionPreference = $prev; Pop-Location }
    Write-Host "[log] $log"
    return $code
}

switch ($Action) {
    'Detect'  { exit (Invoke-Ewr @('--list') 'list') }
    'Status'  { exit (Invoke-Ewr (Build-Args @('--status')) 'status') }
    'Info'    { exit (Invoke-Ewr (Build-Args @('--info')) 'info') }
    'DryRun'  { exit (Invoke-Ewr (Build-Args @('--dry-run')) 'dryrun') }
    'Dump'    { exit (Invoke-Ewr (Build-Args @('--dump')) 'dump') }
    'Restore' {
        if (-not $RestoreFile -or -not (Test-Path -LiteralPath $RestoreFile)) { Fail 'Indique -RestoreFile con un respaldo de Motores\EWR\backups o un archivo --dump.' 2 }
        $full = (Resolve-Path -LiteralPath $RestoreFile).Path
        $c = Invoke-Ewr (Build-Args @('--restore', $full, '--dry-run')) 'restore-plan'
        if ($c -ne 0) { exit $c }
        if (-not $AssumeTyped) {
            $t = Read-Host 'Escriba RESTAURAR para aplicar el plan anterior'
            if ($t -ne 'RESTAURAR') { Write-Host 'Cancelado.'; exit 1 }
        }
        exit (Invoke-Ewr (Build-Args @('--restore', $full, '--yes')) 'restore')
    }
    'Reset' {
        Write-Host ''
        Write-Host 'AVISO: esto reinicia el CONTADOR de la almohadilla de tinta residual. No limpia ni reemplaza la almohadilla fisica.' -ForegroundColor Yellow
        Write-Host '       Si la almohadilla esta saturada, cambiela o limpiela; de lo contrario la tinta puede derramarse.' -ForegroundColor Yellow
        Write-Host ''
        Write-Host '== Paso 1/2: simulacro (no escribe nada) ==' -ForegroundColor Cyan
        $c = Invoke-Ewr (Build-Args @('--dry-run')) 'dryrun'
        if ($c -ne 0) { Fail "El simulacro fallo (codigo $c). No se escribio nada." $c }
        Write-Host ''
        Write-Host '== Paso 2/2: reinicio real ==' -ForegroundColor Cyan
        if (-not $AssumeTyped) {
            $t = Read-Host 'Escriba RESET (mayusculas) para continuar, cualquier otra cosa cancela'
            if ($t -ne 'RESET') { Write-Host 'Cancelado. No se escribio nada.'; exit 1 }
        }
        # --yes only answers EWR's final question; its model-mismatch/error gates still apply.
        $c = Invoke-Ewr (Build-Args @('--yes')) 'reset'
        if ($c -eq 0) {
            Write-Host ''
            Write-Host '[OK] Reinicio verificado. APAGUE la impresora con su boton fisico y vuelva a encenderla para confirmar el cambio.' -ForegroundColor Green
            Write-Host '     Respaldo de los bytes anteriores: Motores\EWR\backups\'
            $maint = Join-Path $PSScriptRoot 'Maintenance.ps1'
            if (Test-Path -LiteralPath $maint) {
                & $maint -Action Record -Task counter_reset | Out-Null
                & $maint -Action Advice -Brief
            }
        } else {
            Write-Host "[ERROR] El reinicio no se completo (codigo $c). Revise el log y use 'Paquete de soporte' si necesita ayuda." -ForegroundColor Red
        }
        exit $c
    }
}
