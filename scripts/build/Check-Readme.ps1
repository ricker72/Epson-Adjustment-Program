# Check-Readme.ps1 - valida README (scripts/build)
$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$Root = Split-Path -Parent (Split-Path -Parent $ScriptDir)
$c = Get-Content -LiteralPath (Join-Path $Root 'README.md') -Raw
Write-Host ("lineas={0} bytes={1}" -f ($c -split "`n").Count, $c.Length)
Write-Host ("headers={0}" -f ([regex]::Matches($c,'^##?\s','Multiline').Count))
foreach ($k in @('Doctor-USB','SECURITY.md','docs/DISCLAIMER','docs/STRUCTURE','AdjProg')) {
  if ($c.Contains($k)) { Write-Host ("[OK] {0}" -f $k) -ForegroundColor Green }
  else { Write-Host ("[XX] falta {0}" -f $k) -ForegroundColor Red }
}
