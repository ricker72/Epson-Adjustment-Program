# Compatibility shim -> scripts/build/Firmar-Setup.ps1
param([switch]$InstalarCert)
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
& (Join-Path $here 'scripts\build\Firmar-Setup.ps1') @PSBoundParameters
