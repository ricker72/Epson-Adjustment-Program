# Estructura del repositorio

Guía de organización del proyecto **Epson-Adjustment-Program** (capa MIT + motor de terceros).

## Principios

1. **Raíz limpia** — solo entrada de usuario, metadatos de GitHub y binarios del motor que deben vivir junto al EXE.
2. **`docs/`** — toda la documentación (manuales, arquitectura, disclaimer, diseños).
3. **`scripts/`** — PowerShell y herramientas de la *capa* (runtime vs build vs análisis).
4. **`tests/`** — pruebas automatizadas sin impresora.
5. **`motor/` / `layer/`** — metadatos de versión (JSON), no mezclar SemVer de capa con RAW del motor.
6. **Launchers `.bat` en raíz** — accesibles con doble clic; internamente pueden llamar a `scripts\`.

## Árbol objetivo

```
Epson-Adjustment-Program/
├── README.md                 # Portada (español)
├── LICENSE                   # MIT (solo capa)
├── SECURITY.md               # Política de seguridad (inglés, GitHub Security)
├── .gitattributes
│
├── docs/                     # ★ Toda la documentación
│   ├── STRUCTURE.md          # Este archivo
│   ├── ARCHITECTURE.md       # Motor vs capa
│   ├── DISCLAIMER.md         # Aviso legal
│   ├── MANUAL_EPSON_RESET.md
│   ├── WIZARD_PANEL_MODERNO.md
│   └── manuals/              # PDF, HTML, TXT de usuario
│
├── scripts/                  # ★ Scripts de la capa
│   ├── runtime/              # Uso diario (Doctor, verificar, panel)
│   ├── build/                # Empaquetado, firma, zip, Inno helpers
│   └── analysis/             # PE, strings, experimentos
│
├── tests/                    # Ya existe
│   ├── PortRules.ps1
│   ├── Test-*.ps1
│   └── Run-AllTests.ps1
│
├── motor/                    # Metadatos motor RAW
│   └── VERSION.json
├── layer/                    # Metadatos capa SemVer
│   └── VERSION.json
│
├── Motores/                  # Kits adicionales (p. ej. SC-T5475)
│
├── tools/                    # Opcional: Python de parcheo/análisis
│   └── python/
│
├── logs/                     # Generado en runtime (gitignore recomendado)
├── dist/                     # ZIPs de release locales (gitignore recomendado)
│
├── # --- Entrada de usuario (raíz) ---
├── ABRIR_Panel_Moderno_v2.bat
├── Doctor-USB.bat
├── INICIAR_AdjProg_Win8_10_x64.bat
├── INSTALAR_EpsonReset.bat
│
└── # --- Motor (raíz por compatibilidad de rutas del EXE) ---
    AdjProg.exe
    AdjProg_Win10_x64ready.exe
    apdadrv.dll
    StrGene.dll
```

## Por qué el motor sigue en la raíz

AdjProg y sus DLL suelen resolverse por **directorio de trabajo / misma carpeta que el EXE**. Moverlos a `motor/bin/` obliga a cambiar todos los lanzadores y puede romper installs existentes.  
Regla: **binarios del motor en raíz (o en la carpeta de instalación)**; **metadatos** en `motor/VERSION.json`.

## Scripts: runtime vs build vs analysis

| Carpeta | Ejemplos | Quién lo ejecuta |
|:---|:---|:---|
| `scripts/runtime/` | `Doctor-USB.ps1`, `Verificar-Instalacion.ps1`, `AdjProg_Modern_Launcher.ps1` | Usuario final |
| `scripts/build/` | `Build-Zip.ps1`, `Firmar-Setup.ps1`, empaquetado | Mantenedor |
| `scripts/analysis/` | `analyze_adjprog.ps1`, checks de PE | Desarrollador |
| `tests/` | `Test-PortDetection.ps1` | CI / mantenedor |

Los `.bat` de la raíz deben permanecer como **wrappers de una línea** cuando el `.ps1` se mueva, por ejemplo:

```bat
@echo off
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\runtime\Doctor-USB.ps1"
```

## Documentación en `docs/`

| Archivo | Contenido |
|:---|:---|
| `DISCLAIMER.md` | Aviso legal completo |
| `ARCHITECTURE.md` | Motor RAW vs capa SemVer |
| `MANUAL_EPSON_RESET.md` | Manual paso a paso |
| `WIZARD_PANEL_MODERNO.md` | Diseño del wizard |
| `STRUCTURE.md` | Esta guía |
| `manuals/` | PDF / HTML / TXT de usuario |

`README.md` se queda en la raíz (convención GitHub) y enlaza a `docs/`.

## Qué no meter en git

- `logs/`, `dist/`, `__pycache__/`, `*.pyc`
- Backups grandes (`*.bak_*`) si ya no se necesitan
- Certificados de firma, secretos CI
- ZIPs duplicados si ya están en GitHub Releases

## Migración gradual (recomendado)

1. **Hecho / en curso:** docs → `docs/`, `SECURITY.md`, esta guía.  
2. **Siguiente:** mover PS1 de análisis a `scripts/analysis/`, build a `scripts/build/`.  
3. **Después:** runtime PS1 a `scripts/runtime/` actualizando los `.bat`.  
4. **Opcional:** Python de parcheo a `tools/python/`.  
5. Limpiar placeholders (`Wizard-Part*.ps1` vacíos, `RESTORE_NOTE.txt`) cuando el launcher estable esté consolidado.

## Referencias

- [SECURITY.md](../SECURITY.md)
- [ARCHITECTURE.md](./ARCHITECTURE.md)
- [LICENSE](../LICENSE)
