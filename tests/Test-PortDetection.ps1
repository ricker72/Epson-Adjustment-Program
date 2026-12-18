# Test-PortDetection.ps1 — automated tests for port / model rules
# No printer or admin required.
$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. (Join-Path $here 'PortRules.ps1')

$script:Passed = 0
$script:Failed = 0

function Assert-True($cond, $msg) {
    if ($cond) {
        Write-Host "  [PASS] $msg" -ForegroundColor Green
        $script:Passed++
    } else {
        Write-Host "  [FAIL] $msg" -ForegroundColor Red
        $script:Failed++
    }
}

function Assert-Eq($actual, $expected, $msg) {
    Assert-True ($actual -eq $expected) ("$msg (got='$actual' expected='$expected')")
}

Write-Host "`n=== Test-PortDetection ===" -ForegroundColor Cyan

# USB ports should be Correct
Assert-Eq (Get-PortVerdict 'USB001') 'Correct' 'USB001 is Correct'
Assert-Eq (Get-PortVerdict 'USB002') 'Correct' 'USB002 is Correct'
Assert-Eq (Get-PortVerdict 'USB') 'Correct' 'USB bare is Correct'
Assert-True (Test-IsUsbPrinterPort 'USB001') 'Test-IsUsbPrinterPort USB001'

# Network / WSD should FailNetwork
Assert-Eq (Get-PortVerdict 'WSD-abc') 'FailNetwork' 'WSD fails'
Assert-Eq (Get-PortVerdict 'TCP_IP_192.168.1.10') 'FailNetwork' 'TCP fails'
Assert-Eq (Get-PortVerdict 'EP7EAAED') 'FailNetwork' 'EP7E pattern fails'
Assert-Eq (Get-PortVerdict 'IP_192.168.0.5') 'FailNetwork' 'IP_ fails'
Assert-True (Test-IsNetworkOrWsdPort 'WSD-1') 'Test-IsNetworkOrWsdPort WSD'
Assert-True (Test-IsNetworkOrWsdPort 'WiFi') 'Test-IsNetworkOrWsdPort WiFi'

# Unknown
Assert-Eq (Get-PortVerdict 'LPT1') 'Unknown' 'LPT1 unknown'
Assert-Eq (Get-PortVerdict 'FILE:') 'Unknown' 'FILE unknown'

# Epson model names
Assert-True (Test-IsEpsonModelName 'EPSON L3250 Series') 'Epson L3250 name'
Assert-True (Test-IsEpsonModelName 'L1210') 'L1210 name'
Assert-True (-not (Test-IsEpsonModelName 'HP LaserJet')) 'Non-Epson name'

# VID
Assert-True (Test-IsEpsonUsbInstanceId 'USB\VID_04B8&PID_1234\0001') 'VID_04B8'
Assert-True (-not (Test-IsEpsonUsbInstanceId 'USB\VID_03F0&PID_0001\1')) 'Non-Epson VID'

# Supported models
Assert-True (Test-IsSupportedModel 'L3250') 'L3250 supported'
Assert-True (Test-IsSupportedModel 'l3251') 'l3251 case-insensitive'
Assert-True (-not (Test-IsSupportedModel 'L3110')) 'L3110 not in this kit'
Assert-Eq (Get-SupportedModels).Count 6 'six supported models'

Write-Host "`nPortDetection: $($script:Passed) passed, $($script:Failed) failed" -ForegroundColor $(if ($script:Failed) { 'Red' } else { 'Green' })
if ($script:Failed -gt 0) { exit 1 } else { exit 0 }
