# PortRules.ps1 — pure helpers for USB/WSD port classification (no hardware)
# Used by Doctor-USB diagnostics and by automated tests.

function Test-IsUsbPrinterPort {
    param([Parameter(Mandatory)][string]$PortName)
    return [bool]($PortName -match '^USB\d*$' -or $PortName -match '^USB\d{3}$')
}

function Test-IsNetworkOrWsdPort {
    param([Parameter(Mandatory)][string]$PortName)
    return [bool]($PortName -match 'WSD|TCP|IP_|EP7E|Red|Network|WLAN|Wi-?Fi' )
}

function Get-PortVerdict {
    <#
      Returns: Correct | FailNetwork | Unknown
    #>
    param([Parameter(Mandatory)][string]$PortName)
    if (Test-IsUsbPrinterPort $PortName) { return 'Correct' }
    if (Test-IsNetworkOrWsdPort $PortName) { return 'FailNetwork' }
    return 'Unknown'
}

function Test-IsEpsonModelName {
    param([Parameter(Mandatory)][string]$Name)
    return [bool]($Name -match 'Epson|L1210|L3210|L3250|L3251|L3260|L5290')
}

function Test-IsEpsonUsbInstanceId {
    param([Parameter(Mandatory)][string]$InstanceId)
    # Epson USB vendor ID
    return [bool]($InstanceId -match 'VID_04B8')
}

function Get-SupportedModels {
    return @('L1210', 'L3210', 'L3250', 'L3251', 'L3260', 'L5290')
}

function Test-IsSupportedModel {
    param([Parameter(Mandatory)][string]$Model)
    $m = $Model.Trim().ToUpperInvariant()
    return (Get-SupportedModels | ForEach-Object { $_.ToUpperInvariant() }) -contains $m
}

# This file is dot-sourced by scripts and tests, not imported as a PowerShell module.
