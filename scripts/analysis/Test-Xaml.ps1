# Test-Xaml.ps1 - valida el XAML real usado por el bootstrap del launcher.
$ErrorActionPreference = 'Stop'
$ScriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
$Root = Split-Path -Parent (Split-Path -Parent $ScriptDir)
$LauncherPath = Join-Path $Root 'AdjProg_Modern_Launcher.ps1'

if (-not (Test-Path -LiteralPath $LauncherPath -PathType Leaf)) {
    throw ('No se encontró el launcher: {0}' -f $LauncherPath)
}

$bootstrap = Get-Content -LiteralPath $LauncherPath -Raw -Encoding UTF8
$urlLine = $bootstrap -split '\r?\n' |
    Where-Object { $_ -match '^\s*\$url\s*=' } |
    Select-Object -First 1

if (-not $urlLine) {
    throw 'No se encontró la URL de descarga en el bootstrap.'
}

$url = $urlLine.Substring($urlLine.IndexOf('=') + 1).Trim().Trim("'")
if ($url -notmatch '^https://raw\.githubusercontent\.com/ricker72/Epson-Adjustment-Program/[0-9a-f]{40}/AdjProg_Modern_Launcher\.ps1$') {
    throw ('La URL del launcher debe apuntar a un commit SHA inmutable: {0}' -f $url)
}

Write-Host ('Descargando la versión fijada del launcher para validar: {0}' -f $url)
$response = Invoke-WebRequest -Uri $url -UseBasicParsing -ErrorAction Stop
$wizard = [string]$response.Content

if ([string]::IsNullOrWhiteSpace($wizard)) {
    throw 'La descarga del launcher devolvió contenido vacío.'
}

$xamlMatch = [regex]::Match($wizard, '(?s)\[xml\]\s*\$Xaml\s*=\s*@"(.*?)"@')
if (-not $xamlMatch.Success) {
    throw 'No se encontró el bloque XAML en el launcher descargado.'
}

$xaml = $xamlMatch.Groups[1].Value
[xml]$parsedXml = $xaml
if ($parsedXml.DocumentElement.LocalName -ne 'Window') {
    throw ('Se esperaba un elemento raíz Window y se encontró {0}.' -f $parsedXml.DocumentElement.LocalName)
}

Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase
[void][Windows.Markup.XamlReader]::Parse($xaml)
Write-Host 'XAML launcher OK (bootstrap + fuente remota fijada + parseo WPF).'
