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
  'scripts\runtime\Doctor-USB.ps1','Doctor-USB.ps1','Doctor-USB.bat',
  'INSTALAR_EpsonReset.bat','ABRIR_Panel_Moderno_v2.bat',
  'EpsonReset.iss','scripts\build\Firmar-Setup.ps1','scripts\runtime\Verificar-Instalacion.ps1',
  'scripts\runtime\Get-EWR.ps1','scripts\runtime\Invoke-EWR.ps1','scripts\runtime\Export-SupportBundle.ps1',
  'scripts\runtime\Maintenance.ps1','maintenance\schedule.json',
  'motor\EWR.json','Motores\EWR\LICENSE-EWR-Apache-2.0.txt','EpsonReset-Menu.ps1','EWR-Reset.bat',
  'THIRD_PARTY_NOTICES.md','SECURITY.md','docs\DISCLAIMER.md','README.md'
)
# Fail closed: every listed file must exist, otherwise the ZIP would be incomplete.
$missing = $rel | Where-Object { -not (Test-Path (Join-Path $Src $_)) }
if ($missing) {
  Write-Host 'ERROR: faltan archivos requeridos para el paquete:' -ForegroundColor Red
  $missing | ForEach-Object { Write-Host ('  - {0}' -f $_) -ForegroundColor Red }
  exit 1
}
# Stage with the repo-relative layout so scripts\runtime\... keeps its folder
# (Compress-Archive -LiteralPath on files alone flattens everything to the ZIP root).
$stage = Join-Path ([System.IO.Path]::GetTempPath()) ('EpsonReset-stage-' + [guid]::NewGuid().ToString('N'))
try {
  foreach ($r in $rel) {
    $target = Join-Path $stage $r
    New-Item -ItemType Directory -Path (Split-Path -Parent $target) -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $Src $r) -Destination $target
  }
  if (Test-Path $Dst) { Remove-Item $Dst -Force }
  Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $Dst
} finally {
  if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
}
Get-Item $Dst | Select-Object FullName, Length, LastWriteTime | Format-List | Out-String -Width 200 | Write-Host
