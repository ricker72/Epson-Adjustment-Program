# Test-Maintenance.ps1 - maintenance advisor + Doctor USB warning (no printer needed).
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$script:Passed = 0
$script:Failed = 0
function Assert-True($cond, $msg) {
    if ($cond) { Write-Host "  [PASS] $msg" -ForegroundColor Green; $script:Passed++ }
    else { Write-Host "  [FAIL] $msg" -ForegroundColor Red; $script:Failed++ }
}
function P([string[]]$parts) { $p = $root; foreach ($x in $parts) { $p = Join-Path $p $x }; return $p }
$pw = (Get-Process -Id $PID).Path
$maint = P @('scripts', 'runtime', 'Maintenance.ps1')
$data = Join-Path ([System.IO.Path]::GetTempPath()) ('maint-' + [guid]::NewGuid().ToString('N'))

function Status([string]$today, [string[]]$extra = @()) {
    $out = & $pw -NoProfile -File $maint -Action Status -Json -DataDir $data -Today $today @extra | Out-String
    return @($out | ConvertFrom-Json)
}
function Due($rows) { @($rows | Where-Object { $_.due } | ForEach-Object { $_.id }) }

Write-Host "`n=== Test-Maintenance ===" -ForegroundColor Cyan

# schedule sanity
$s = Get-Content -LiteralPath (P @('maintenance', 'schedule.json')) -Raw -Encoding UTF8 | ConvertFrom-Json
foreach ($id in @('pad_check', 'head_alignment', 'nozzle_check', 'feed_rollers', 'adf_rollers')) {
    $t = @($s.tasks | Where-Object { $_.id -eq $id })
    Assert-True ($t.Count -eq 1) "schedule has task $id"
    if ($t.Count -eq 1) {
        Assert-True (($t[0].interval_pages -gt 0) -and ($t[0].interval_days -gt 0)) "$id has positive page and day intervals"
        Assert-True ($t[0].name_es -and $t[0].name_en -and $t[0].how_es -and $t[0].how_en) "$id is bilingual"
    }
}
Assert-True ($s.core_warning_es.Count -ge 3 -and $s.core_warning_en.Count -ge 3) 'core warning present in es and en'
Assert-True ($s.disclaimer_es -match 'NO cifras oficiales') 'intervals are labelled as non-official'

# static: Doctor and wrapper wiring, ASCII
$doc = Get-Content -LiteralPath (P @('scripts', 'runtime', 'Doctor-USB.ps1')) -Raw
Assert-True ($doc -match 'NO limpia ni cambia las almohadillas') 'Doctor USB warns that reset does not clean the pads'
Assert-True ($doc -match 'alineacion de cabezal y limpieza de rodillos') 'Doctor USB mentions head alignment and roller cleaning'
Assert-True ($doc -match "Maintenance\.ps1") 'Doctor USB calls Maintenance.ps1'
$ewrw = Get-Content -LiteralPath (P @('scripts', 'runtime', 'Invoke-EWR.ps1')) -Raw
Assert-True ($ewrw -match 'counter_reset') 'Invoke-EWR records the reset and shows the advisory'
$bytes = [System.IO.File]::ReadAllBytes($maint)
Assert-True (@($bytes | Where-Object { $_ -gt 127 }).Count -eq 0) 'Maintenance.ps1 is ASCII only (PS 5.1 safe)'

# behaviour
$r = Status '2026-01-01'
Assert-True ((Due $r).Count -eq 4) 'fresh install: 4 core tasks pending (no records)'
Assert-True (-not ((Due $r) -contains 'adf_rollers')) 'ADF task hidden by default'
Assert-True ((Due (Status '2026-01-01' @('-HasAdf'))) -contains 'adf_rollers') 'ADF task shown with -HasAdf'

& $pw -NoProfile -File $maint -Action Record -Task all -Pages 1000 -DataDir $data -Today 2026-01-10 | Out-Null
Assert-True ((Due (Status '2026-01-20')).Count -eq 0) 'after logging all: nothing due 10 days later'

& $pw -NoProfile -File $maint -Action Status -Pages 1600 -DataDir $data -Today 2026-01-20 | Out-Null
$d = Due (Status '2026-01-20')
Assert-True (($d -contains 'nozzle_check') -and ($d.Count -eq 1)) '600 pages later: only nozzle check due (500-page limit)'

$d = Due (Status '2026-02-15')
Assert-True ($d -contains 'nozzle_check') '36 days later: nozzle check due by date (30-day limit)'

& $pw -NoProfile -File $maint -Action Record -Task all -Pages 1600 -DataDir $data -Today 2026-02-20 | Out-Null
& $pw -NoProfile -File $maint -Action Record -Task counter_reset -DataDir $data -Today 2026-03-01 | Out-Null
$r = Status '2026-03-02'
$pad = $r | Where-Object { $_.id -eq 'pad_check' }
Assert-True ($pad.due -and $pad.reasons -match 'reinicio') 'counter reset after the last check forces a pad check'
& $pw -NoProfile -File $maint -Action Record -Task pad_check -DataDir $data -Today 2026-03-02 | Out-Null
Assert-True (-not ((Status '2026-03-03' | Where-Object { $_.id -eq 'pad_check' }).due)) 'logging the pad check clears the reminder'

$null = & $pw -NoProfile -File $maint -Action Record -Task nonsense -DataDir $data 2>&1
Assert-True ($LASTEXITCODE -eq 2) 'unknown task id is rejected (exit 2)'

$txt = & $pw -NoProfile -File $maint -Action Advice -Brief -DataDir $data -Today 2026-03-03 | Out-String
Assert-True ($txt -match 'AVISO IMPORTANTE') 'advice prints the core warning'
$txt = & $pw -NoProfile -File $maint -Action Advice -Brief -Lang en -DataDir $data -Today 2026-03-03 | Out-String
Assert-True ($txt -match 'IMPORTANT') 'advice works in English'

# Invoke-EWR integration (fake engine; POSIX shell needed)
$isWin = ($PSVersionTable.PSEdition -eq 'Desktop') -or ($env:OS -eq 'Windows_NT')
if (-not $isWin) {
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('ewrm-' + [guid]::NewGuid().ToString('N'))
    foreach ($d in @('Motores/EWR', 'scripts/runtime', 'motor', 'maintenance')) { $null = New-Item -ItemType Directory -Path (Join-Path $tmp $d) -Force }
    Copy-Item (P @('scripts', 'runtime', 'Invoke-EWR.ps1')) (Join-Path $tmp 'scripts/runtime/')
    Copy-Item $maint (Join-Path $tmp 'scripts/runtime/')
    Copy-Item (P @('motor', 'EWR.json')) (Join-Path $tmp 'motor/')
    Copy-Item (P @('maintenance', 'schedule.json')) (Join-Path $tmp 'maintenance/')
    $fake = Join-Path $tmp 'Motores/EWR/ewr.exe'
    Set-Content -LiteralPath $fake -Value "#!/bin/sh`nexit 0`n"
    & chmod +x $fake
    $dd = Join-Path $tmp 'data'
    $env:EPSONRESET_DATA_DIR = $dd
    $out = & $pw -NoProfile -File (Join-Path $tmp 'scripts/runtime/Invoke-EWR.ps1') -Action Reset -SkipHashCheck -AssumeTyped | Out-String
    Remove-Item Env:\EPSONRESET_DATA_DIR
    Assert-True (Test-Path (Join-Path $dd 'maintenance.json')) 'successful reset writes maintenance.json'
    Assert-True ((Get-Content (Join-Path $dd 'maintenance.json') -Raw) -match 'last_reset') 'reset date recorded'
    Assert-True ($out -match 'AVISO IMPORTANTE') 'successful reset shows the maintenance warning'
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
}
Remove-Item $data -Recurse -Force -ErrorAction SilentlyContinue

Write-Host "`nPassed: $script:Passed  Failed: $script:Failed"
if ($script:Failed -gt 0) { exit 1 } else { exit 0 }
