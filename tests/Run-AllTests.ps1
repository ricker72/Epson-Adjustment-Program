# Run-AllTests.ps1 — entry point for automated layer tests
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$failed = 0

Write-Host 'Epson Reset — automated tests (layer v2.x / motor RAW 1.0.1.1)' -ForegroundColor Cyan
$root = Split-Path -Parent $here
Write-Host ('Root: {0}' -f $root)

$suites = @(
    'Test-PortDetection.ps1',
    'Test-DoctorUSB.ps1',
    'Test-EWR.ps1',
    'Test-Maintenance.ps1'
)

foreach ($s in $suites) {
    $path = Join-Path $here $s
    if (!(Test-Path $path)) {
        Write-Host ('[FAIL] missing required suite {0}' -f $s) -ForegroundColor Red
        $failed++
        continue
    }
    Write-Host ('>>> Running {0}' -f $s) -ForegroundColor White
    & powershell -NoProfile -ExecutionPolicy Bypass -File $path
    if ($LASTEXITCODE -ne 0) { $failed++ }
}

Write-Host ''
Write-Host '==============================' -ForegroundColor Cyan
if ($failed -eq 0) {
    Write-Host 'ALL SUITES PASSED' -ForegroundColor Green
    exit 0
} else {
    Write-Host ('{0} suite(s) FAILED' -f $failed) -ForegroundColor Red
    exit 1
}
