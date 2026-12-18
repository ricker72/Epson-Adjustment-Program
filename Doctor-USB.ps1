# Compatibility shim — real script lives in scripts/runtime/Doctor-USB.ps1
param([switch]$Quick, [switch]$Fix)
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
& (Join-Path $here 'scripts\runtime\Doctor-USB.ps1') @PSBoundParameters
