# Arquitectura — Motor vs Capa de usuario

Este repositorio separa de forma explícita dos capas con versiones independientes.

```
┌─────────────────────────────────────────────────────────────┐
│  CAPA DE USUARIO  ·  v2.x  (MIT)                            │
│  panel · Doctor USB · instalador · scripts · docs           │
└────────────────────────────▲────────────────────────────────┘
                             │ usa / lanza
┌────────────────────────────┴────────────────────────────────┐
│  MOTOR  ·  RAW 1.0.1.1  (terceros / no MIT)                 │
│  AdjProg*.exe · apdadrv.dll · StrGene.dll                   │
└─────────────────────────────────────────────────────────────┘
```

## Motor — `RAW 1.0.1.1`

| Elemento | Descripción |
|:---|:---|
| **Versión** | `RAW 1.0.1.1` (fija; no se “parchea” de versión de producto) |
| **Archivos** | `AdjProg.exe`, `AdjProg_Win10_x64ready.exe`, `apdadrv.dll`, `StrGene.dll` |
| **Origen** | Adjustment Program de servicio Epson (terceros) |
| **Licencia** | No cubierta por MIT del repo — ver [LICENSE](../LICENSE) y [DISCLAIMER.md](./DISCLAIMER.md) |
| **Función** | Habla por USB con la EEPROM y resetea *Waste Ink Pad Counter* |
| **Metadatos** | [motor/VERSION.json](../motor/VERSION.json) |

Parches de compatibilidad (manifest embebido, OSVer, LAA) se aplican **sobre** el motor y se documentan en la capa, pero el identificador del motor sigue siendo **RAW 1.0.1.1**.

## Capa de usuario — `v2.x`

| Elemento | Descripción |
|:---|:---|
| **Versión** | SemVer en [layer/VERSION.json](../layer/VERSION.json) |
| **Archivos** | Doctor USB, panel moderno, instalador, scripts, docs |
| **Licencia** | MIT |
| **Función** | UX, diagnóstico USB, instalador, compat Windows 8/10/11, guardián de puertos |

La capa **nunca** debe mezclar su número de versión con el del motor. Un cambio solo en scripts/panel = bump de capa. Un cambio del binario AdjProg = nuevo id de motor.

## Reglas de versionado

1. **Motor** se etiqueta solo como `RAW x.y.z.w`.
2. **Capa** usa SemVer: `MAJOR.MINOR.PATCH`.
3. Releases de GitHub = versión de **capa**; en las notas se indica `motor: RAW 1.0.1.1`.
4. Instalador Inno y ZIP: nombre con versión de capa (`EpsonReset-v2.x.x-...`).

## Tests

| Suite | Qué valida |
|:---|:---|
| [tests/Test-DoctorUSB.ps1](../tests/Test-DoctorUSB.ps1) | Estructura Doctor + metadatos + puertos |
| [tests/Test-PortDetection.ps1](../tests/Test-PortDetection.ps1) | USB vs WSD/TCP |

```powershell
.\tests\Run-AllTests.ps1
```

## Ver también

- [STRUCTURE.md](./STRUCTURE.md) — carpetas del repo
- [SECURITY.md](../SECURITY.md) — política de seguridad (inglés)
- [DISCLAIMER.md](./DISCLAIMER.md) — aviso legal
