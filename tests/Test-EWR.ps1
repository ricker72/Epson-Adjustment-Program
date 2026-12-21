# Test-EWR.ps1 - hardware-independent tests for the EWR integration layer.
# Uses a fake engine for flow tests; the real ewr.exe is only touched if present.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$root = Split-Path -Parent $here
$script:Passed = 0
$script:Failed = 0
function Assert-True($cond, $msg) {
    if ($cond) { Write-Host "  [PASS] $msg" -ForegroundColor Green; $script:Passed++ }
    else { Write-Host "  [FAIL] $msg" -ForegroundColor Red; $script:Failed++ }
}
function P([string[]]$parts) { $p = $root; foreach ($x in $parts) { $p = Join-Path $p $x }; return $p }

Write-Host "`n=== Test-EWR ===" -ForegroundColor Cyan

# 1. files exist
foreach ($f in @(@('motor','EWR.json'), @('scripts','runtime','Get-EWR.ps1'), @('scripts','runtime','Invoke-EWR.ps1'),
                 @('scripts','runtime','Export-SupportBundle.ps1'), @('EpsonReset-Menu.ps1'), @('EWR-Reset.bat'),
                 @('Motores','EWR','LICENSE-EWR-Apache-2.0.txt'))) {
    Assert-True (Test-Path -LiteralPath (P $f)) ("exists: " + ($f -join '/'))
}

# 2. manifest sanity
$m = Get-Content -LiteralPath (P @('motor','EWR.json')) -Raw | ConvertFrom-Json
Assert-True ($m.sha256_zip -match '^[0-9a-f]{64}$') 'manifest: zip sha256 is 64 hex chars'
Assert-True ($m.files.'ewr.exe' -match '^[0-9a-f]{64}$') 'manifest: ewr.exe sha256 is 64 hex chars'
Assert-True ($m.url -like 'https://github.com/RxNaison/Epson-Waste-Reset/releases/download/*') 'manifest: URL points to the upstream release'
Assert-True ($m.url -like "*$($m.tag)*") 'manifest: URL matches tag'
Assert-True ($m.license -eq 'Apache-2.0') 'manifest: license recorded'

# 3. safety properties of the scripts (static)
$inv = Get-Content -LiteralPath (P @('scripts','runtime','Invoke-EWR.ps1')) -Raw
$get = Get-Content -LiteralPath (P @('scripts','runtime','Get-EWR.ps1')) -Raw
Assert-True ($inv -match "'--dry-run'") 'Invoke-EWR: reset performs a dry-run first'
Assert-True ($inv -match "-ne 'RESET'") 'Invoke-EWR: requires typed RESET confirmation'
Assert-True ($inv -notmatch '--force-yes') 'Invoke-EWR: never uses --force-yes'
Assert-True ($inv -notmatch '--cartridge') 'Invoke-EWR: never arms cartridge reset'
Assert-True ($get -notmatch 'Unblock-File') 'Get-EWR: does not strip Mark-of-the-Web'
Assert-True ($get -match 'sha256_zip') 'Get-EWR: verifies the ZIP hash'
Assert-True ($get -match 'Tls12') 'Get-EWR: forces TLS 1.2 (Windows PowerShell 5.1)'

# 4. non-ASCII bytes would break Windows PowerShell 5.1 (no BOM) - keep scripts ASCII
foreach ($f in @(@('scripts','runtime','Get-EWR.ps1'), @('scripts','runtime','Invoke-EWR.ps1'), @('scripts','runtime','Export-SupportBundle.ps1'), @('EpsonReset-Menu.ps1'))) {
    $bytes = [System.IO.File]::ReadAllBytes((P $f))
    $bad = @($bytes | Where-Object { $_ -gt 127 }).Count
    Assert-True ($bad -eq 0) ("ASCII only: " + ($f -join '/'))
}

# 5. flow tests with a fake engine (only where a POSIX shell can run it, i.e. not Windows PowerShell)
$isWin = ($PSVersionTable.PSEdition -eq 'Desktop') -or ($env:OS -eq 'Windows_NT')
if (-not $isWin) {
    $tmp = Join-Path ([System.IO.Path]::GetTempPath()) ('ewrtest-' + [guid]::NewGuid().ToString('N'))
    $null = New-Item -ItemType Directory -Path (Join-Path (Join-Path $tmp 'Motores') 'EWR') -Force
    $null = New-Item -ItemType Directory -Path (Join-Path $tmp 'scripts/runtime') -Force
    $null = New-Item -ItemType Directory -Path (Join-Path $tmp 'motor') -Force
    Copy-Item (P @('scripts','runtime','Invoke-EWR.ps1')) (Join-Path $tmp 'scripts/runtime/')
    Copy-Item (P @('motor','EWR.json')) (Join-Path $tmp 'motor/')
    $fake = Join-Path $tmp 'Motores/EWR/ewr.exe'
    Set-Content -LiteralPath $fake -Value "#!/bin/sh`necho `"ARGS: `$*`" >> `"`$(dirname `"`$0`")/calls.txt`"`nexit `${FAKE_EXIT:-0}`n"
    & chmod +x $fake
    $calls = Join-Path $tmp 'Motores/EWR/calls.txt'
    $inv2 = Join-Path $tmp 'scripts/runtime/Invoke-EWR.ps1'

    $pw = (Get-Process -Id $PID).Path
    & $pw -NoProfile -File $inv2 -Action Status -Model L3250 | Out-Null
    Assert-True ($LASTEXITCODE -ne 0) 'hash check blocks a modified/unknown ewr.exe (fail closed)'

    Remove-Item $calls -ErrorAction SilentlyContinue
    & $pw -NoProfile -File $inv2 -Action Status -Model L3250 -SkipHashCheck | Out-Null
    $c = Get-Content $calls -Raw
    Assert-True ($c -match '--status' -and $c -match '--model L3250') 'Status passes --status and --model'
    Assert-True ($c -notmatch '--yes') 'Status never passes --yes'

    Remove-Item $calls -ErrorAction SilentlyContinue
    & $pw -NoProfile -File $inv2 -Action Reset -Model L3250 -SkipHashCheck -AssumeTyped | Out-Null
    $lines = @(Get-Content $calls)
    Assert-True ($lines.Count -eq 2) 'Reset runs exactly two engine calls (dry-run, then reset)'
    Assert-True ($lines[0] -match '--dry-run' -and $lines[0] -notmatch '--yes') 'first call is a dry-run without --yes'
    Assert-True ($lines[1] -match '--yes' -and $lines[1] -notmatch '--force-yes') 'second call uses --yes but never --force-yes'

    Remove-Item $calls -ErrorAction SilentlyContinue
    $env:FAKE_EXIT = '1'
    & $pw -NoProfile -File $inv2 -Action Reset -SkipHashCheck -AssumeTyped | Out-Null
    $code = $LASTEXITCODE
    Remove-Item Env:\FAKE_EXIT
    Assert-True ($code -ne 0) 'failed dry-run aborts with non-zero exit'
    Assert-True (@(Get-Content $calls).Count -eq 1) 'failed dry-run: the real reset is never attempted'

    # Models search against a tiny database
    Set-Content (Join-Path $tmp 'Motores/EWR/database.json') '{"models":{"L3250":{},"L3210":{},"XP-970":{}},"keyless_models":{"NX110":{}},"specs":{},"schema_version":1}'
    $out = & $pw -NoProfile -File $inv2 -Action Models -Query 'L32' | Out-String
    Assert-True ($out -match 'L3250' -and $out -match 'L3210' -and $out -notmatch 'XP-970') 'Models filters by query'
    Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
} else {
    Write-Host '  [INFO] flow tests with fake engine skipped on Windows (run on Linux/macOS pwsh or CI job)' -ForegroundColor Yellow
}

# 6. real engine + database (only when installed, e.g. in CI after Get-EWR.ps1)
$db = P @('Motores','EWR','database.json')
if (Test-Path -LiteralPath $db) {
    $d = Get-Content -LiteralPath $db -Raw | ConvertFrom-Json
    $all = @($d.models.PSObject.Properties.Name) + @($d.keyless_models.PSObject.Properties.Name)
    foreach ($model in @('L1210','L3210','L3250','L3251','L3260','L5290')) {
        Assert-True ($all -contains $model) "database covers project model $model"
    }
    Assert-True ($all.Count -gt 1000) "database has > 1000 models ($($all.Count))"
}

Write-Host "`nPassed: $script:Passed  Failed: $script:Failed"
if ($script:Failed -gt 0) { exit 1 } else { exit 0 }
