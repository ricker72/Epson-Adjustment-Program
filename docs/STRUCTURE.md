# Estructura del repositorio

## Árbol actual (post-migración)

```
Epson-Adjustment-Program/
├── README.md
├── LICENSE
├── SECURITY.md                 # Política de seguridad (EN)
├── .gitignore
│
├── docs/
│   ├── README.md
│   ├── STRUCTURE.md
│   ├── ARCHITECTURE.md
│   ├── DISCLAIMER.md
│   ├── WIZARD_PANEL_MODERNO.md
│   └── manuals/
│       ├── README.md
│       └── MANUAL_EPSON_RESET.md
│
├── scripts/
│   ├── README.md
│   ├── runtime/
│   │   ├── Doctor-USB.ps1
│   │   └── Verificar-Instalacion.ps1
│   ├── build/
│   │   ├── Build-Zip.ps1
│   │   ├── Firmar-Setup.ps1
│   │   └── Check-Readme.ps1
│   └── analysis/
│       ├── README.md
│       └── Test-Xaml.ps1
│
├── tests/                      # PortRules + Test-*
├── motor/VERSION.json
├── layer/VERSION.json
├── tools/python/README.md
├── Motores/                    # Kits extra (SC-T5475…)
│
├── # Entrada usuario (raíz)
├── Doctor-USB.bat              # → scripts/runtime
├── ABRIR_Panel_Moderno_v2.bat
├── INICIAR_AdjProg_Win8_10_x64.bat
├── INSTALAR_EpsonReset.bat
├── Doctor-USB.ps1              # shim compat
├── Verificar-Instalacion.ps1   # shim
├── Build-Zip.ps1 / Firmar-Setup.ps1  # shims
│
└── # Motor (raíz)
    AdjProg*.exe, apdadrv.dll, StrGene.dll
```

## Principios

1. Documentación en `docs/`.
2. Scripts de capa en `scripts/{runtime,build,analysis}` con **shims** en raíz para no romper hábitos.
3. Scripts resuelven la raíz del repo buscando `AdjProg*.exe` hacia arriba.
4. Motor EXE/DLL en raíz (rutas del AdjProg).
5. PDF/HTML grandes pueden quedarse temporalmente en raíz.

## Pendiente opcional

- Mover `*.py` de parcheo a `tools/python/` actualizando `ROOT`.
- Mover PDF/HTML a `docs/manuals/`.
- Consolidar `AdjProg_Modern_Launcher.ps1` estable en `scripts/runtime/`.
- Eliminar backups `*.bak_*` y ZIP duplicados si ya están en Releases.
