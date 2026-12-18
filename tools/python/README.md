# tools/python

Scripts de parcheo / análisis del **motor** (mantenedor).

| Script (raíz actual) | Uso |
|:---|:---|
| `embed_manifest.py` | Incrusta manifest Win10 en EXE |
| `parche_win8_10_x64.py` | Parches de compatibilidad |
| `check_pe_full.py` / `analisis_pe.py` | Inspección PE |
| `analisis_recursos.py` | Recursos |
| `patch_texto_opcionB.py` | Parches de texto |

Por ahora muchos siguen en la **raíz** porque usan rutas relativas al EXE (`AdjProg*.exe` al lado).  
Al moverlos aquí, actualizar `BASE = dirname` para subir dos niveles hasta la raíz del repo.

```python
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
```
