# Arquitectura — Motor vs Capa de usuario

Este repositorio separa de forma explícita dos capas con versiones independientes.

```
┌─────────────────────────────────────────────────────────────┐
│  CAPA DE USUARIO  ·  v2.0.0+  (MIT)                         │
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
| **Licencia** | No cubierta por MIT del repo — ver [LICENSE](./LICENSE) y [DISCLAIMER.md](./DISCLAIMER.md) |
| **Función** | Habla por USB con la EEPROM y resetea *Waste Ink Pad Counter* |
| **Metadatos** | [motor/VERSION.json](./motor/VERSION.json) |

Parches de compatibilidad (manifest embebido, OSVer, LAA) se aplican **sobre** el motor y se documentan en la capa, pero el identificador del motor sigue siendo **RAW 1.0.1.1**.

## Capa de usuario — `v2.0.0+`

| Elemento | Descripción |
|:---|:---|
| **Versión actual** | `2.0.0` |
| **Archivos** | `Doctor-USB.ps1/.bat`, `AdjProg_Modern_*`, `EpsonReset.iss`, `INSTALAR_*.bat`, `INICIAR_*.bat`, `Verificar-Instalacion.ps1`, `Firmar-Setup.ps1`, docs |
| **Licencia** | MIT |
| **Función** | UX, diagnóstico USB, instalador, compat Windows 8/10/11, guardián de puertos |
| **Metadatos** | [layer/VERSION.json](./layer/VERSION.json) |

La capa **nunca** debe mezclar su número de versión con el del motor. Un cambio solo en scripts/panel = bump de capa (`2.0.1`, `2.1.0`…). Un cambio del binario AdjProg = nuevo motor (p. ej. otra RAW), no un bump de capa.

## Reglas de versionado

1. **Motor** se etiqueta solo como `RAW x.y.z.w` (o el string que traiga el kit original).
2. **Capa** usa SemVer: `MAJOR.MINOR.PATCH` a partir de `2.0.0`.
3. Releases de GitHub: `v2.0.0` = capa; en las notas se indica `motor: RAW 1.0.1.1`.
4. El instalador Inno y los ZIP de distribución deben llevar el número de **capa** en el nombre (`EpsonReset-v2.0.0-...`).

## Tests

| Suite | Qué valida |
|:---|:---|
| [tests/Test-DoctorUSB.ps1](./tests/Test-DoctorUSB.ps1) | Clasificación de puertos, detección de patrones WSD/USB, helpers del Doctor |
| [tests/Test-PortDetection.ps1](./tests/Test-PortDetection.ps1) | Reglas USB vs red/WSD y nombres de puerto |

Ejecutar (PowerShell 5.1+ / 7):

```powershell
# Desde la raíz del repo
.\tests\Run-AllTests.ps1
```

Los tests de lógica de puertos **no requieren** impresora ni admin. Los checks de hardware real siguen en `Doctor-USB.ps1` y `Verificar-Instalacion.ps1`.
