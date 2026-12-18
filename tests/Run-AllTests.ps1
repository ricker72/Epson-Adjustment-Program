# Run-AllTests.ps1 — entry point for automated layer tests
$ErrorActionPreference = 'Continue'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$failed = 0

Write-Host "Epson Reset — automated tests (layer v2.x / motor RAW 1.0.1.1)" -ForegroundColor Cyan
Write-Host "Root: $(Split-Path -Parent $here)`n"

$suites = @(
    'Test-PortDetection.ps1',
    'Test-DoctorUSB.ps1'
)

foreach ($s in $suites) {
    $path = Join-Path $here $s
    if (!(Test-Path $path)) {
        Write-Host "[SKIP] missing $s" -ForegroundColor Yellow
        continue
    }
    Write-Host ">>> Running $s" -ForegroundColor White
    & powershell -NoProfile -ExecutionPolicy Bypass -File $path
    if ($LASTEXITCODE -ne 0) { $failed++ }
}

Write-Host "`n==============================" -ForegroundColor Cyan
if ($failed -eq 0) {
    Write-Host "ALL SUITES PASSED" -ForegroundColor Green
    exit 0
} else {
    Write-Host "$failed suite(s) FAILED" -ForegroundColor Red
    exit 1
}
