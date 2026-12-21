---
title: "Epson Reset — Adjustment Program L1210 L3210 L3250 L3251 L3260 L5290"
description: "Resetea el contador Waste Ink Pad Counter. Guía completa, 6 modelos, Win 8/8.1/10/11 + USB total."
lang: es
---

<div align="center">

# 🖨️✨ EPSON RESET ✨🖨️

## 🔧 Adjustment Program — Waste Ink Pad Counter Reset 🔧

### 🌱 EcoTank L1210 · L3210 · L3250 · L3251 · L3260 · L5290

**Capa de usuario `v2.x`** · **Motor `RAW 1.0.1.1`**

![Layer](https://img.shields.io/badge/Capa-v2.x-blue?style=for-the-badge)
![Motor](https://img.shields.io/badge/Motor-RAW_1.0.1.1-purple?style=for-the-badge)
![Mod](https://img.shields.io/badge/Modelos-6_en_1-success?style=for-the-badge&logo=printer&logoColor=white)
![Win](https://img.shields.io/badge/Windows-8_8.1_10_11-0078D6?style=for-the-badge&logo=windows&logoColor=white)
![License](https://img.shields.io/badge/License-MIT_capa-green?style=for-the-badge)
![Security](https://img.shields.io/badge/Security-Policy-red?style=for-the-badge)

</div>

---

## ⚠️ Aviso legal y descargo de responsabilidad

> [!WARNING]
> **Este software no es oficial de Epson.** Se distribuye con fines de documentación y soporte comunitario. Su uso es **bajo su propia responsabilidad**.

**Puntos clave:**

- No está afiliado, respaldado ni aprobado por Seiko Epson Corporation.
- Solo reinicia el **contador lógico** de la almohadilla de tinta residual. **No reemplaza ni limpia la almohadilla física**.
- Un uso incorrecto puede dañar la EEPROM o anular la garantía.
- Los binarios del **motor** son de terceros; verifica hashes y escanea con antivirus.

📄 **Documento completo:** [docs/DISCLAIMER.md](./docs/DISCLAIMER.md)  
🔒 **Security policy (English):** [SECURITY.md](./SECURITY.md)

---

## 📑 Índice

- [Aviso legal](#️-aviso-legal-y-descargo-de-responsabilidad)
- [Arquitectura](#-arquitectura-motor-vs-capa)
- [Organización del repo](#-organización-del-repositorio)
- [¿De qué trata?](#-de-qué-trata-esta-aplicación)
- [Modelos](#-modelos-soportados)
- [Inicio rápido](#-inicio-rápido-60-segundos)
- [Tests](#-tests-automatizados)
- [Documentación](#-documentación)
- [Licencia](#-licencia)
- [Ayuda](#-ayuda)

## Arquitectura: motor vs capa

| Capa | Versión | Qué incluye | Licencia |
|:---|:---|:---|:---|
| **Motor** | `RAW 1.0.1.1` | `AdjProg*.exe`, DLLs | Terceros (no MIT) |
| **Capa de usuario** | `v2.x` | Doctor USB, panel, instalador, scripts, docs | **MIT** |

Detalle: [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md) · [motor/VERSION.json](./motor/VERSION.json) · [layer/VERSION.json](./layer/VERSION.json)

## Organización del repositorio

```
docs/       → manuales, disclaimer, arquitectura, diseños
scripts/    → runtime / build / analysis (migración gradual)
tests/      → pruebas automatizadas
motor/      → VERSION.json del motor
layer/      → VERSION.json de la capa
*.bat       → entrada de usuario (raíz)
AdjProg*    → motor (raíz, por compatibilidad de rutas)
```

Guía completa: [docs/STRUCTURE.md](./docs/STRUCTURE.md)

## ¿De qué trata esta aplicación?

**Tu Epson cuenta cuánta tinta bota al limpiar cabezales. Al llegar al 100% se bloquea. Esta app pone ese contador en 0%.**

| Lo que ves | Lo que hace la app |
|:---|:---|
| Luces tinta + papel / "Service required" | **Check** lee % · **Initialize** pone 0% |

> [!NOTE]
> Solo resetea el *contador lógico*. Si hay derrame físico, cambia la almohadilla con un técnico.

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
> Elige el modelo **exacto**. `L3250 ≠ L3251`.

## 🆕 Motor abierto EWR (≈1450 modelos)

Además del AdjProg clásico (L1210–L5290), la capa **v2.3.0** integra el motor de código abierto
[EWR](https://github.com/RxNaison/Epson-Waste-Reset) (Apache-2.0): doble clic en **`EWR-Reset.bat`** →
detectar → estado → simulacro → reinicio con respaldo y verificación. Descarga fijada por SHA-256, sin `Unblock-File`.
Tras reiniciar, **Doctor USB avisa que hay que revisar las almohadillas** y recuerda alineación de cabezal y limpieza de rodillos ([docs/MANTENIMIENTO.md](./docs/MANTENIMIENTO.md)).  
Guía: [docs/EWR_INTEGRACION.md](./docs/EWR_INTEGRACION.md) · Avisos: [THIRD_PARTY_NOTICES.md](./THIRD_PARTY_NOTICES.md)

## Inicio rápido (60 segundos)

1. USB impresora → PC y enciende.
2. Ejecutar como administrador.
3. **Select** → modelo → puerto **USB00x** → OK.
4. **Particular Adjustment Mode** → **Waste Ink Pad Counter** → OK.
5. 3 casillas → **Check** → mira el %.
6. 3 casillas → **Initialize** → OK → **apaga la impresora** → **Finish**.

Recomendado: `INICIAR_AdjProg_Win8_10_x64.bat` o `AdjProg_Win10_x64ready.exe`.  
Antes: `Doctor-USB.bat`.

## Tests automatizados

El workflow **Windows validation** ejecuta las pruebas en Windows Server 2022 en cada PR hacia `main`, además de validar la sintaxis PowerShell y el XAML del launcher. Los logs quedan disponibles como artefacto de Actions.

Guía: [docs/TESTING_WINDOWS.md](./docs/TESTING_WINDOWS.md) · [Estado del workflow](../../actions/workflows/windows-validation.yml)

```powershell
.\tests\Run-AllTests.ps1
.\scripts\analysis\Test-Xaml.ps1
```

## Documentación

| Recurso | Ruta |
|:---|:---|
| Índice docs | [docs/README.md](./docs/README.md) |
| Estructura | [docs/STRUCTURE.md](./docs/STRUCTURE.md) |
| Arquitectura | [docs/ARCHITECTURE.md](./docs/ARCHITECTURE.md) |
| Disclaimer | [docs/DISCLAIMER.md](./docs/DISCLAIMER.md) |
| Wizard panel | [docs/WIZARD_PANEL_MODERNO.md](./docs/WIZARD_PANEL_MODERNO.md) |
| Manual (raíz, pendiente migrar) | [MANUAL_EPSON_RESET.md](./MANUAL_EPSON_RESET.md) |
| Security policy | [SECURITY.md](./SECURITY.md) |
| Licencia MIT | [LICENSE](./LICENSE) |

## Archivos principales

| Archivo | Capa | Uso |
|:---|:---|:---|
| `AdjProg_Win10_x64ready.exe` | Motor | EXE + manifest |
| `Doctor-USB.bat` / `.ps1` | Capa | Diagnóstico USB |
| `ABRIR_Panel_Moderno_v2.bat` | Capa | Wizard / panel |
| `INICIAR_AdjProg_Win8_10_x64.bat` | Capa | Lanzador |
| `INSTALAR_EpsonReset.bat` | Capa | Instalador |

## Licencia

**Capa** (scripts, panel, docs): **MIT** — [LICENSE](./LICENSE)  
**Motor** (`AdjProg*`, DLLs): **no cubierto** por MIT — [docs/DISCLAIMER.md](./docs/DISCLAIMER.md)

## Ayuda

[Issues](https://github.com/ricker72/Epson-Adjustment-Program/issues) con: modelo, Windows, foto del error, salida de `Doctor-USB`.

---

*Capa v2.x · Motor RAW 1.0.1.1 · MIT (capa) · No oficial de Epson*  
[docs/](./docs/) · [SECURITY.md](./SECURITY.md) · [LICENSE](./LICENSE)
