# Get-EWR.ps1 - downloads and VERIFIES the EWR engine (fail closed). Windows PowerShell 5.1+.
# Source of truth: motor/EWR.json (tag, URL and SHA-256 hashes). Nothing is extracted
# or copied unless the ZIP hash matches. Mark-of-the-Web is NOT removed.
[CmdletBinding()]
param(
    [switch]$Force,
    [string]$ZipPath   # offline: use a ZIP you downloaded yourself (still hash-verified)
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$manifestPath = Join-Path (Join-Path $root 'motor') 'EWR.json'
if (-not (Test-Path -LiteralPath $manifestPath)) { Write-Host "[ERROR] Falta $manifestPath" -ForegroundColor Red; exit 1 }
$m = Get-Content -LiteralPath $manifestPath -Raw | ConvertFrom-Json
$dest = $root
foreach ($part in $m.install_dir.Split('/')) { $dest = Join-Path $dest $part }
$exe = Join-Path $dest 'ewr.exe'

function Get-Sha256([string]$Path) { (Get-FileHash -LiteralPath $Path -Algorithm SHA256).Hash.ToLowerInvariant() }

if ((Test-Path -LiteralPath $exe) -and -not $Force) {
    if ((Get-Sha256 $exe) -eq $m.files.'ewr.exe') {
        Write-Host "[OK] EWR $($m.tag) ya instalado y verificado en $dest" -ForegroundColor Green
        exit 0
    }
    Write-Host '[WARN] ewr.exe existe pero su hash NO coincide con motor/EWR.json. Use -Force para reemplazarlo.' -ForegroundColor Yellow
    exit 1
}

$tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('ewr-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $tmp | Out-Null
try {
    if ($ZipPath) {
        $zip = (Resolve-Path -LiteralPath $ZipPath).Path
        Write-Host "[*] Usando ZIP local: $zip"
    } else {
        [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
        $zip = Join-Path $tmp $m.asset
        Write-Host "[*] Descargando $($m.url)"
        Invoke-WebRequest -Uri $m.url -OutFile $zip -UseBasicParsing
    }
    $zipHash = Get-Sha256 $zip
    if ($zipHash -ne $m.sha256_zip) {
        Write-Host '[ERROR] El hash SHA-256 del ZIP no coincide. NO se instala nada.' -ForegroundColor Red
        Write-Host "        esperado: $($m.sha256_zip)"
        Write-Host "        obtenido: $zipHash"
        exit 1
    }
    Write-Host '[OK] Hash del ZIP verificado.' -ForegroundColor Green
    $x = Join-Path $tmp 'x'
    Expand-Archive -LiteralPath $zip -DestinationPath $x -Force
    $inner = Join-Path $x 'EWR'
    if (-not (Test-Path -LiteralPath (Join-Path $inner 'ewr.exe'))) { $inner = $x }
    foreach ($name in @('ewr.exe', 'database.json')) {
        $f = Join-Path $inner $name
        if (-not (Test-Path -LiteralPath $f)) { Write-Host "[ERROR] El ZIP no contiene $name" -ForegroundColor Red; exit 1 }
        if ((Get-Sha256 $f) -ne $m.files.$name) { Write-Host "[ERROR] Hash inesperado en $name" -ForegroundColor Red; exit 1 }
    }
    New-Item -ItemType Directory -Path $dest -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $inner 'ewr.exe') -Destination $exe -Force
    Copy-Item -LiteralPath (Join-Path $inner 'database.json') -Destination (Join-Path $dest 'database.json') -Force
    Write-Host "[OK] EWR $($m.tag) instalado en $dest" -ForegroundColor Green
    Write-Host '     Licencia Apache-2.0: Motores\EWR\LICENSE-EWR-Apache-2.0.txt'
    exit 0
} finally {
    if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue }
}
