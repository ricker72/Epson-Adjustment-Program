# Maintenance.ps1 - maintenance reminders after a counter reset (Windows PowerShell 5.1+).
# Data-driven by maintenance\schedule.json. Your records live OUTSIDE the install folder:
#   %LOCALAPPDATA%\EpsonReset\maintenance.json   (override with -DataDir or $env:EPSONRESET_DATA_DIR)
# Pages = prints + copies (+ scans if you wish). Read the counter on the printer panel or with Invoke-EWR -Action Info.
[CmdletBinding()]
param(
    [ValidateSet('Advice', 'Status', 'Record')][string]$Action = 'Advice',
    [string]$Task,            # Record: task id, 'all', or 'counter_reset'
    [int]$Pages = -1,         # current printer page counter (optional)
    [ValidateSet('es', 'en')][string]$Lang = 'es',
    [switch]$Brief,           # only the core warning + what is due
    [switch]$Json,            # machine-readable status
    [switch]$HasAdf,          # include ADF tasks
    [string]$DataDir,
    [string]$Today            # yyyy-MM-dd, test hook
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$schedPath = Join-Path (Join-Path $root 'maintenance') 'schedule.json'
if (-not (Test-Path -LiteralPath $schedPath)) { Write-Host "[!!] Falta $schedPath" -ForegroundColor Yellow; exit 0 }
$sched = Get-Content -LiteralPath $schedPath -Raw -Encoding UTF8 | ConvertFrom-Json

if (-not $DataDir) { $DataDir = $env:EPSONRESET_DATA_DIR }
if (-not $DataDir) { $DataDir = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'EpsonReset' }
$stateFile = Join-Path $DataDir 'maintenance.json'
$inv = [Globalization.CultureInfo]::InvariantCulture
$todayDate = if ($Today) { [datetime]::ParseExact($Today, 'yyyy-MM-dd', $inv) } else { (Get-Date).Date }
function D([datetime]$d) { $d.ToString('yyyy-MM-dd', $inv) }
function L($o, [string]$name) { $o.PSObject.Properties[$name + '_' + $Lang].Value }

# ---- state: { pages_now, last_reset, tasks: { id: { date, pages } } } ----
$state = [ordered]@{ pages_now = $null; last_reset = $null; tasks = [ordered]@{} }
if (Test-Path -LiteralPath $stateFile) {
    try {
        $raw = Get-Content -LiteralPath $stateFile -Raw -Encoding UTF8 | ConvertFrom-Json
        if ($raw.pages_now -ne $null) { $state.pages_now = [int]$raw.pages_now }
        if ($raw.last_reset) { $state.last_reset = [string]$raw.last_reset }
        if ($raw.tasks) { foreach ($p in $raw.tasks.PSObject.Properties) { $state.tasks[$p.Name] = [ordered]@{ date = [string]$p.Value.date; pages = $p.Value.pages } } }
    } catch { Write-Host "[!!] maintenance.json ilegible, se ignora: $_" -ForegroundColor Yellow }
}
function Save-State {
    New-Item -ItemType Directory -Force -Path $DataDir | Out-Null
    ($state | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath $stateFile -Encoding UTF8
}

$tasks = @($sched.tasks | Where-Object { (-not $_.applies_to) -or ($_.applies_to -eq 'adf' -and $HasAdf) })

if ($Action -eq 'Record') {
    if (-not $Task) { Write-Host '[ERROR] Indique -Task <id|all|counter_reset>' -ForegroundColor Red; exit 2 }
    if ($Pages -ge 0) { $state.pages_now = $Pages }
    $ids = @($sched.tasks | ForEach-Object { $_.id })
    if ($Task -eq 'counter_reset') {
        $state.last_reset = D $todayDate
    } else {
        $targets = if ($Task -eq 'all') { @($tasks | ForEach-Object { $_.id }) } elseif ($ids -contains $Task) { @($Task) } else { $null }
        if (-not $targets) { Write-Host "[ERROR] Tarea desconocida '$Task'. Validas: $($ids -join ', '), all, counter_reset" -ForegroundColor Red; exit 2 }
        foreach ($t in $targets) { $state.tasks[$t] = [ordered]@{ date = D $todayDate; pages = $state.pages_now } }
    }
    Save-State
    Write-Host "[OK] Registrado: $Task ($(D $todayDate))" -ForegroundColor Green
    exit 0
}
if ($Pages -ge 0) { $state.pages_now = $Pages; Save-State }

# ---- evaluate ----
$rows = @()
foreach ($t in $tasks) {
    $reasons = @()
    $rec = $state.tasks[$t.id]
    if (-not $rec) {
        $reasons += $(if ($Lang -eq 'es') { 'sin registro: haga la tarea y registrela' } else { 'no record: do it and log it' })
    } else {
        $age = ($todayDate - [datetime]::ParseExact($rec.date, 'yyyy-MM-dd', $inv)).Days
        if ($t.interval_days -and $age -ge [int]$t.interval_days) {
            $reasons += $(if ($Lang -eq 'es') { "hace $age dias (limite $($t.interval_days))" } else { "$age days ago (limit $($t.interval_days))" })
        }
        if ($t.interval_pages -and $state.pages_now -ne $null -and $rec.pages -ne $null) {
            $used = [int]$state.pages_now - [int]$rec.pages
            if ($used -ge [int]$t.interval_pages) {
                $reasons += $(if ($Lang -eq 'es') { "$used impresiones/copias desde entonces (limite $($t.interval_pages))" } else { "$used prints/copies since then (limit $($t.interval_pages))" })
            }
        }
        if ($t.after_reset -and $state.last_reset -and ($rec.date -lt $state.last_reset)) {
            $reasons += $(if ($Lang -eq 'es') { 'hubo un reinicio de contador despues de la ultima revision' } else { 'a counter reset happened after the last check' })
        }
    }
    $rows += [pscustomobject]@{ id = $t.id; name = (L $t 'name'); how = (L $t 'how'); due = ($reasons.Count -gt 0); reasons = ($reasons -join '; ') }
}

if ($Json) { $rows | ConvertTo-Json -Depth 4; exit 0 }

$warn = if ($Lang -eq 'es') { $sched.core_warning_es } else { $sched.core_warning_en }
Write-Host ''
Write-Host $(if ($Lang -eq 'es') { '*** AVISO IMPORTANTE: el contador reiniciado no significa almohadillas limpias ***' } else { '*** IMPORTANT: a reset counter does not mean clean pads ***' }) -ForegroundColor Yellow
foreach ($w in $warn) { Write-Host " - $w" -ForegroundColor Yellow }
$due = @($rows | Where-Object { $_.due })
Write-Host ''
if ($due.Count -gt 0) {
    Write-Host $(if ($Lang -eq 'es') { "Pendiente / vencido ($($due.Count)):" } else { "Due ($($due.Count)):" }) -ForegroundColor Red
    foreach ($r in $due) { Write-Host ("  [!!] {0} - {1}" -f $r.name, $r.reasons) -ForegroundColor Red }
} else {
    Write-Host $(if ($Lang -eq 'es') { '[OK] Sin tareas de mantenimiento vencidas segun sus registros.' } else { '[OK] No maintenance tasks are due according to your records.' }) -ForegroundColor Green
}
if (-not $Brief) {
    Write-Host ''
    Write-Host $(if ($Lang -eq 'es') { 'Plan de mantenimiento (por impresiones + copias, o por fecha, lo que ocurra primero):' } else { 'Maintenance plan (by prints + copies, or by date, whichever comes first):' }) -ForegroundColor Cyan
    foreach ($t in $tasks) {
        $r = $rows | Where-Object { $_.id -eq $t.id }
        Write-Host ("  * {0}: cada {1} paginas o {2} dias" -f $r.name, $t.interval_pages, $t.interval_days)
        Write-Host ("      {0}" -f $r.how)
    }
    Write-Host ''
    Write-Host $(if ($Lang -eq 'es') { $sched.disclaimer_es } else { $sched.disclaimer_en }) -ForegroundColor DarkGray
    Write-Host $(if ($Lang -eq 'es') { 'Registrar: Maintenance.ps1 -Action Record -Task head_alignment -Pages <contador actual>' } else { 'Log it: Maintenance.ps1 -Action Record -Task head_alignment -Pages <current counter>' }) -ForegroundColor DarkGray
}
exit 0
