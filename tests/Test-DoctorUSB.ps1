# Test-DoctorUSB.ps1 — structural + logic tests around Doctor-USB
# Does not require a live printer. Validates script presence, motor files list,
# and port classification used by Doctor-USB section 3.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
. (Join-Path $here 'PortRules.ps1')

$script:Passed = 0
$script:Failed = 0

function Assert-True($cond, $msg) {
    if ($cond) {
        Write-Host "  [PASS] $msg" -ForegroundColor Green
        $script:Passed++
    } else {
        Write-Host "  [FAIL] $msg" -ForegroundColor Red
        $script:Failed++
    }
}

Write-Host "`n=== Test-DoctorUSB ===" -ForegroundColor Cyan

# Layer scripts exist
$doctor = Join-Path $root 'scripts\runtime\Doctor-USB.ps1'
Assert-True (Test-Path $doctor) 'Doctor-USB.ps1 exists'
Assert-True (Test-Path (Join-Path $root 'Doctor-USB.ps1')) 'root compatibility shim exists'
Assert-True (Test-Path (Join-Path $root 'Doctor-USB.bat')) 'Doctor-USB.bat exists'
Assert-True (Test-Path (Join-Path $root 'Verificar-Instalacion.ps1')) 'Verificar-Instalacion.ps1 exists'

# Doctor script references motor files and USB rules
if (Test-Path $doctor) {
    $src = Get-Content -Raw $doctor
    Assert-True ($src -match 'AdjProg_Win10_x64ready\.exe') 'Doctor checks AdjProg_Win10_x64ready.exe'
    Assert-True ($src -match 'apdadrv\.dll') 'Doctor checks apdadrv.dll'
    Assert-True ($src -match 'StrGene\.dll') 'Doctor checks StrGene.dll'
    Assert-True ($src -match 'VID_04B8') 'Doctor looks for Epson VID_04B8'
    Assert-True ($src -match 'WSD|TCP') 'Doctor flags WSD/TCP ports'
    Assert-True ($src -match '\^USB') 'Doctor accepts ^USB ports'
    Assert-True ($src -match 'param\(\[switch\]\$Quick') 'Doctor has -Quick switch'
    Assert-True ($src -match '\[switch\]\$Fix') 'Doctor has -Fix switch'
}

# Version metadata present
$motorVer = Join-Path $root 'motor\VERSION.json'
$layerVer = Join-Path $root 'layer\VERSION.json'
Assert-True (Test-Path $motorVer) 'motor/VERSION.json exists'
Assert-True (Test-Path $layerVer) 'layer/VERSION.json exists'

if (Test-Path $motorVer) {
    $m = Get-Content -Raw $motorVer | ConvertFrom-Json
    Assert-True ($m.id -eq 'RAW 1.0.1.1') 'motor id is RAW 1.0.1.1'
    Assert-True ($m.component -eq 'motor') 'motor component tag'
}
if (Test-Path $layerVer) {
    $l = Get-Content -Raw $layerVer | ConvertFrom-Json
    Assert-True ($l.version -match '^2\.') 'layer version is 2.x'
    Assert-True ($l.requires_motor -eq 'RAW 1.0.1.1') 'layer requires RAW 1.0.1.1'
}

# Simulate Doctor section-3 verdicts for sample printers (no Get-Printer needed)
$samples = @(
    @{ Name = 'EPSON L3250 Series'; Port = 'USB001'; Expect = 'Correct' },
    @{ Name = 'EPSON L3210'; Port = 'USB002'; Expect = 'Correct' },
    @{ Name = 'EPSON L3250 Series'; Port = 'WSD-abc-def'; Expect = 'FailNetwork' },
    @{ Name = 'EPSON L5290'; Port = 'EP7EAAED'; Expect = 'FailNetwork' }
)
foreach ($s in $samples) {
    $v = Get-PortVerdict $s.Port
    Assert-True ($v -eq $s.Expect) ("{0} on {1} -> {2}" -f $s.Name, $s.Port, $s.Expect)
}

Write-Host "`nDoctorUSB: $($script:Passed) passed, $($script:Failed) failed" -ForegroundColor $(if ($script:Failed) { 'Red' } else { 'Green' })
if ($script:Failed -gt 0) { exit 1 } else { exit 0 }
