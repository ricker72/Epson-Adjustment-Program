# ============================================================
# EPSON Adjustment Program - Panel Moderno v2.2 (loader)
# ============================================================
param([switch]$Elevated)
$ErrorActionPreference = 'SilentlyContinue'
$Global:WizardRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$p1 = Join-Path $Global:WizardRoot 'Wizard-Part1.ps1'
$p2 = Join-Path $Global:WizardRoot 'Wizard-Part2.ps1'
if (-not (Test-Path $p1) -or -not (Test-Path $p2)) {
    try {
        Add-Type -AssemblyName PresentationFramework
        [System.Windows.MessageBox]::Show("Faltan Wizard-Part1.ps1 / Wizard-Part2.ps1 en:`n$Global:WizardRoot") | Out-Null
    } catch {
        Write-Host "Faltan Wizard-Part1.ps1 / Wizard-Part2.ps1"
    }
    exit 1
}
$code = (Get-Content -LiteralPath $p1 -Raw) + "`n" + (Get-Content -LiteralPath $p2 -Raw)
Invoke-Expression $code
