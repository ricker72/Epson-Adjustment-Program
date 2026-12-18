# Compatibility shim -> scripts/build/Build-Zip.ps1
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
& (Join-Path $here 'scripts\build\Build-Zip.ps1')
