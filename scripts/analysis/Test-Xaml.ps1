# Test-Xaml.ps1 - valida XAML del launcher (scripts/analysis)
$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$Root = Split-Path -Parent (Split-Path -Parent $ScriptDir)
$c = Get-Content -LiteralPath (Join-Path $Root 'AdjProg_Modern_Launcher.ps1') -Raw
$m = [regex]::Match($c, '\[xml\]\$Xaml = @"(?s)(.*)"@')
if (-not $m.Success) { Write-Host 'No se encontro bloque XAML (launcher bootstrap?)'; exit 1 }
$x = $m.Groups[1].Value
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
try { [Windows.Markup.XamlReader]::Parse($x) | Out-Null; Write-Host 'XAML launcher OK' }
catch { Write-Host ("XAML ERROR: " + $_.Exception.Message); exit 1 }
