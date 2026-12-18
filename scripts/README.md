# Scripts (capa de usuario)

```
scripts/
  runtime/   Doctor-USB.ps1, Verificar-Instalacion.ps1
  build/     Build-Zip.ps1, Firmar-Setup.ps1, Check-Readme.ps1
  analysis/  Test-Xaml.ps1
```

Los `.bat` en la **raiz** del repo llaman a estas rutas. Los scripts resuelven la raiz del repo buscando `AdjProg*.exe` hacia arriba.

Ejemplos:

```powershell
.\scripts\runtime\Doctor-USB.ps1 -Fix
.\scripts\runtime\Verificar-Instalacion.ps1
.\scripts\build\Build-Zip.ps1
.\scripts\build\Firmar-Setup.ps1
```

Ver [docs/STRUCTURE.md](../docs/STRUCTURE.md).
