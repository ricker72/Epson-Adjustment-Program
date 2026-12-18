# Scripts (capa de usuario)

Organización prevista de PowerShell y herramientas de la capa MIT.

```
scripts/
  runtime/    # Doctor-USB, Verificar-Instalacion, panel launcher
  build/      # Build-Zip, Firmar-Setup, empaquetado
  analysis/   # analyze_adjprog, checks PE / experimentales
```

## Estado actual

Muchos `.ps1` siguen en la **raíz** del repo para no romper rutas de los `.bat` existentes.
La migración debe hacerse **junto con** actualizar los launchers, por ejemplo:

```bat
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\runtime\Doctor-USB.ps1"
```

Ver [docs/STRUCTURE.md](../docs/STRUCTURE.md).

## Tests

Las pruebas automatizadas están en [`tests/`](../tests/), no aquí.
