# ============================================================
# EPSON Adjustment Program - Panel Moderno v2.2 (loader)
# ============================================================
param([switch]$Elevated)
$ErrorActionPreference = 'SilentlyContinue'
$Global:WizardRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$parts = @('W0.ps1','W1.ps1','W2.ps1','W3.ps1')
$missing = @()
foreach ($p in $parts) {
  if (-not (Test-Path (Join-Path $Global:WizardRoot $p))) { $missing += $p }
}
if ($missing.Count -gt 0) {
  try {
    Add-Type -AssemblyName PresentationFramework
    [System.Windows.MessageBox]::Show("Faltan: $($missing -join ', ')") | Out-Null
  } catch { Write-Host "Faltan: $($missing -join ', ')" }
  exit 1
}
$code = ($parts | ForEach-Object { Get-Content -LiteralPath (Join-Path $Global:WizardRoot $_) -Raw }) -join "`n"
Invoke-Expression $code
