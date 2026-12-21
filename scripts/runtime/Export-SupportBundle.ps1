# Export-SupportBundle.ps1 - builds a ZIP you can attach to a bug report, with serial numbers,
# IP addresses and your Windows user name redacted. Review it before sharing.
[CmdletBinding()]
param([string]$OutDir)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
if (-not $OutDir) { $OutDir = $root }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$stage = Join-Path ([System.IO.Path]::GetTempPath()) ('support-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Path $stage | Out-Null

function Protect-Text([string]$t) {
    $t = [regex]::Replace($t, '(?i)\b(SN|SERN|SERIAL(?:\s*NUMBER)?)\s*[:=]\s*[^;\s,]+', '$1=<redacted>')
    $t = [regex]::Replace($t, '\b\d{1,3}(\.\d{1,3}){3}\b', '<ip>')
    $t = [regex]::Replace($t, '(?i)([A-Z]:\\Users\\)[^\\\s"]+', '$1<user>')
    return $t
}

try {
    $info = New-Object System.Collections.Generic.List[string]
    $info.Add("Generated: $(Get-Date -Format s)")
    $info.Add("PowerShell: $($PSVersionTable.PSVersion)")
    try { $os = Get-CimInstance Win32_OperatingSystem; $info.Add("Windows: $($os.Caption) $($os.Version) $($os.OSArchitecture)") } catch { $info.Add('Windows: (no disponible)') }
    foreach ($v in @('layer\VERSION.json', 'motor\VERSION.json', 'motor\EWR.json')) {
        $p = Join-Path $root $v
        if (Test-Path -LiteralPath $p) { $info.Add("--- $v"); $info.Add((Get-Content -LiteralPath $p -Raw)) }
    }
    $ewrExe = Join-Path (Join-Path (Join-Path $root 'Motores') 'EWR') 'ewr.exe'
    if (Test-Path -LiteralPath $ewrExe) { $info.Add("ewr.exe sha256: $((Get-FileHash -LiteralPath $ewrExe -Algorithm SHA256).Hash.ToLowerInvariant())") }
    Set-Content -LiteralPath (Join-Path $stage 'system.txt') -Value (Protect-Text ($info -join "`r`n")) -Encoding UTF8

    $sources = @()
    $sources += Get-ChildItem -LiteralPath (Join-Path $root 'logs') -Filter '*.log' -File -ErrorAction SilentlyContinue
    $sources += Get-ChildItem -LiteralPath (Join-Path (Join-Path $root 'Motores') 'EWR') -Filter 'ewr_trace.log' -File -ErrorAction SilentlyContinue
    foreach ($f in $sources) {
        Set-Content -LiteralPath (Join-Path $stage $f.Name) -Value (Protect-Text (Get-Content -LiteralPath $f.FullName -Raw)) -Encoding UTF8
    }
    $zip = Join-Path $OutDir "support-bundle-$stamp.zip"
    Compress-Archive -Path (Join-Path $stage '*') -DestinationPath $zip -Force
    Write-Host "[OK] Paquete de soporte: $zip" -ForegroundColor Green
    Write-Host '     Se ocultaron numeros de serie, IPs y su nombre de usuario. Revise el contenido antes de compartirlo.'
    Write-Host '     No incluye respaldos de EEPROM (Motores\EWR\backups) por privacidad.'
} finally {
    if (Test-Path -LiteralPath $stage) { Remove-Item -LiteralPath $stage -Recurse -Force -ErrorAction SilentlyContinue }
}
