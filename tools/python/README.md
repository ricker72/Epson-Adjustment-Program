# tools/python

Scripts de parcheo y analisis del **motor** (mantenedor). Los binarios siguen en la **raiz del repo**.

## Uso

Desde la raiz del repositorio:

```bat
python tools\python\parche_win8_10_x64.py
python tools\python\embed_manifest.py
python tools\python\check_pe_full.py
python tools\python\analisis_pe.py
python tools\python\analisis_recursos.py
python tools\python\patch_texto_opcionB.py
python tools\python\AdjProg_Modern.py
```

Los shims en la raiz (`embed_manifest.py`, etc.) reenvian aqui.

## Dependencias

- Python 3.8+
- `pefile` para varios scripts: `pip install pefile`

## Layout

| Archivo | Rol |
|:---|:---|
| `repo_paths.py` | `ROOT` = raiz del repo |
| `parche_win8_10_x64.py` | OSVer 6.0 + LAA |
| `embed_manifest.py` | RT_MANIFEST en EXE |
| `check_pe_full.py` | Diagnostico PE |
| `analisis_*.py` | Inspeccion |
| `patch_texto_opcionB.py` | Parche de cadena |
| `AdjProg_Modern.py` | Panel tkinter experimental |
