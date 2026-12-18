# Compatibility shim -> scripts/runtime/Verificar-Instalacion.ps1
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
& (Join-Path $here 'scripts\runtime\Verificar-Instalacion.ps1')
