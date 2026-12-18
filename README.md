---
title: "Epson Reset — Adjustment Program L1210 L3210 L3250 L3251 L3260 L5290"
description: "Resetea el contador Waste Ink Pad Counter. Guía completa, 6 modelos, Win 8/8.1/10/11 + USB total. v2.0.0 con manifest embebido + instalador + Doctor USB."
lang: es
---

<div align="center">

# 🖨️✨ EPSON RESET ✨🖨️

## 🔧 Adjustment Program — Waste Ink Pad Counter Reset 🔧

### 🌱 EcoTank L1210 · L3210 · L3250 · L3251 · L3260 · L5290

**Capa de usuario `v2.0.0`** · **Motor `RAW 1.0.1.1`**

> [!TIP]
> 🆕 **v2.0.0 (Oct 2026):** manifest Win8/10/11 **incrustado** en el EXE, instalador `Program Files (x86)` + `Doctor USB` para 2.0 / 3.x / C / Hub / Dock / WSD.

![Layer](https://img.shields.io/badge/Capa-v2.0.0-blue?style=for-the-badge)
![Motor](https://img.shields.io/badge/Motor-RAW_1.0.1.1-purple?style=for-the-badge)
![Mod](https://img.shields.io/badge/Modelos-6_en_1-success?style=for-the-badge&logo=printer&logoColor=white)
![Win](https://img.shields.io/badge/Windows-8_8.1_10_11-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![USB](https://img.shields.io/badge/USB-2.0_3.x_C_Doctor-orange?style=for-the-badge&logo=usb&logoColor=white)
![License](https://img.shields.io/badge/License-MIT_capa-green?style=for-the-badge)

</div>

---

## ⚠️ Aviso legal y descargo de responsabilidad

> [!WARNING]
> **Este software no es oficial de Epson.** Se distribuye con fines de documentación y soporte comunitario. Su uso es **bajo su propia responsabilidad**.

**Puntos clave:**

- No está afiliado, respaldado ni aprobado por Seiko Epson Corporation.
- Solo reinicia el **contador lógico** de la almohadilla de tinta residual. **No reemplaza ni limpia la almohadilla física**.
- Un uso incorrecto, interrupción del proceso o modelo equivocado puede dañar la EEPROM o anular la garantía del fabricante.
- Los binarios del **motor** son de terceros; se recomienda verificar hashes y escanear con antivirus.

📄 **Documento completo:** [DISCLAIMER.md](./DISCLAIMER.md)

---

## 📑 Índice

- [⚠️ Aviso legal](#️-aviso-legal-y-descargo-de-responsabilidad)
- [Arquitectura (motor vs capa)](#-arquitectura-motor-vs-capa)
- [¿De qué trata?](#-de-qué-trata-esta-aplicación)
- [Modelos](#-modelos-soportados)
- [Inicio rápido](#-inicio-rápido-60-segundos)
- [Tests automatizados](#-tests-automatizados)
- [Documentación completa](#-documentación-completa)
- [Licencia](#-licencia)
- [Ayuda](#-ayuda)

## Arquitectura: motor vs capa

| Capa | Versión | Qué incluye | Licencia |
|:---|:---|:---|:---|
| **Motor** | `RAW 1.0.1.1` | `AdjProg.exe`, `AdjProg_Win10_x64ready.exe`, `apdadrv.dll`, `StrGene.dll` | Terceros (no MIT) |
| **Capa de usuario** | `v2.0.0` | Doctor USB, panel moderno, instalador, scripts, docs | **MIT** |

- El **motor** no cambia de número de versión cuando solo se mejoran scripts o el panel.
- La **capa** usa SemVer (`2.0.0`, `2.0.1`, …). Releases de GitHub = versión de capa; en las notas se indica `motor: RAW 1.0.1.1`.
- Detalle: [ARCHITECTURE.md](./ARCHITECTURE.md) · metadatos: [motor/VERSION.json](./motor/VERSION.json) · [layer/VERSION.json](./layer/VERSION.json)

## ¿De qué trata esta aplicación?

**Tu Epson cuenta cuánta tinta bota al limpiar cabezales. Al llegar al 100% se bloquea. Esta app pone ese contador en 0%.**

| Lo que ves | Lo que hace la app |
|:---|:---|
| Luces tinta + papel parpadean / "Service required" | Lee el % con **Check** y lo pone en **0%** con **Initialize** |

> [!NOTE]
> Solo resetea el *contador lógico*. Si hay derrame físico, cambia la almohadilla o instala desfogue externo con un técnico.

## Modelos soportados

| Modelo | Tipo | Elige en Select |
|:---|:---|:---:|
| **L1210** | Solo imprime A4 EcoTank | `L1210` |
| **L3210** | Imprime + Copia + Escanea | `L3210` |
| **L3250** | + WiFi + WiFi Direct | `L3250` |
| **L3251** | Variante regional L3250 | `L3251` |
| **L3260** | + Dúplex automático | `L3260` |
| **L5290** | 4 en 1 + ADF + Fax + Ethernet | `L5290` |

> [!CAUTION]
> Elige el modelo **exacto**. `L3250 ≠ L3251`. Si fallas dará `Communication Error`.

## Inicio rápido (60 segundos)

1. Conecta USB impresora → PC y enciende.
2. Clic derecho en la app → **Ejecutar como administrador**.
3. **Select** → tu modelo → puerto **USB00x** → OK.
4. **Particular Adjustment Mode** → **Waste Ink Pad Counter** → OK.
5. Marca las 3 casillas → **Check** → mira el %.
6. Marca las 3 casillas → **Initialize** → OK → **apaga la impresora** → **Finish**.

**Recomendado:** usa `INICIAR_AdjProg_Win8_10_x64.bat` o `AdjProg_Win10_x64ready.exe`.  
Antes del reset, ejecuta `Doctor-USB.bat` para diagnosticar el puerto USB.

## Tests automatizados

Pruebas de la **capa** (sin impresora ni admin):

```powershell
.\tests\Run-AllTests.ps1
```

| Suite | Qué valida |
|:---|:---|
| `tests/Test-PortDetection.ps1` | USB vs WSD/TCP/IP, modelos soportados, VID Epson |
| `tests/Test-DoctorUSB.ps1` | Estructura de Doctor-USB, metadatos motor/capa, veredictos de puertos |

Helpers reutilizables: `tests/PortRules.ps1`.

## Documentación completa

- [ARCHITECTURE.md](./ARCHITECTURE.md) — motor vs capa y versionado
- [MANUAL_EPSON_RESET.md](./MANUAL_EPSON_RESET.md) — manual paso a paso
- [Manual PDF](./Manual_Usuario_Epson_Reset_L1210-L5290.pdf)
- [DISCLAIMER.md](./DISCLAIMER.md) — aviso legal completo
- [LICENSE](./LICENSE) — licencia MIT (capa)

## Archivos principales

| Archivo | Capa | Uso |
|:---|:---|:---|
| `AdjProg_Win10_x64ready.exe` | Motor | EXE con manifest embebido |
| `AdjProg.exe` + DLLs | Motor | Kit RAW 1.0.1.1 |
| `INICIAR_AdjProg_Win8_10_x64.bat` | Capa | Lanzador admin + compat |
| `Doctor-USB.bat` / `.ps1` | Capa | Diagnóstico USB |
| `INSTALAR_EpsonReset.bat` | Capa | Instalador |
| `ABRIR_Panel_Moderno_v2.bat` | Capa | Panel moderno |

## Licencia

La **capa de usuario** (scripts, panel, instalador, docs) está bajo **MIT**.

```
MIT License — Copyright (c) 2026 Reymundo (ricker72)
```

📄 [LICENSE](./LICENSE)

> [!IMPORTANT]
> La licencia MIT **no cubre** el motor (`AdjProg*.exe`, `apdadrv.dll`, `StrGene.dll`). Ver [DISCLAIMER.md](./DISCLAIMER.md).

## Ayuda

Abre un [Issue](https://github.com/ricker72/Epson-Adjustment-Program/issues) con:

- Modelo exacto
- Windows (versión)
- Foto del error
- Resultado de `Doctor-USB`

---

*Capa v2.0.0 · Motor RAW 1.0.1.1 · MIT (capa) · No oficial de Epson*  
[ARCHITECTURE.md](./ARCHITECTURE.md) · [LICENSE](./LICENSE) · [DISCLAIMER.md](./DISCLAIMER.md)
