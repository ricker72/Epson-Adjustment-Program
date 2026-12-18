# Build-Zip.ps1 - empaqueta distribucion (scripts/build)
$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
function Resolve-RepoRoot([string]$Start) {
  $probe = $Start
  for ($i = 0; $i -lt 5; $i++) {
    if ((Test-Path (Join-Path $probe 'AdjProg.exe')) -or (Test-Path (Join-Path $probe 'AdjProg_Win10_x64ready.exe'))) { return $probe }
    $parent = Split-Path -Parent $probe
    if (-not $parent -or $parent -eq $probe) { break }
    $probe = $parent
  }
  return (Split-Path -Parent (Split-Path -Parent $Start))
}
$Src = Resolve-RepoRoot $ScriptDir
$Dist = Join-Path $Src 'dist'
if (-not (Test-Path $Dist)) { New-Item -ItemType Directory -Path $Dist | Out-Null }
$Dst = Join-Path $Dist 'EpsonReset-layer-Win8-10-11-USB.zip'
$rel = @(
  'AdjProg_Win10_x64ready.exe','AdjProg.exe','apdadrv.dll','StrGene.dll',
  'AdjProg_Modern_Launcher.ps1',
  'scripts\runtime\Doctor-USB.ps1','Doctor-USB.bat',
  'INSTALAR_EpsonReset.bat','ABRIR_Panel_Moderno_v2.bat',
  'EpsonReset.iss','scripts\build\Firmar-Setup.ps1','scripts\runtime\Verificar-Instalacion.ps1',
  'SECURITY.md','docs\DISCLAIMER.md','README.md'
)
$files = $rel | ForEach-Object { Join-Path $Src $_ } | Where-Object { Test-Path $_ }
if (Test-Path $Dst) { Remove-Item $Dst -Force }
Compress-Archive -LiteralPath $files -DestinationPath $Dst
Get-Item $Dst | Select-Object FullName, Length, LastWriteTime | Format-List | Out-String -Width 200 | Write-Host
