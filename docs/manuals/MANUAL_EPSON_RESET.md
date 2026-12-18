# Manual de Usuario — Epson Reset

> **Copia canónica completa (histórico git):**  
> [MANUAL_EPSON_RESET.md @ f740f7f](https://github.com/ricker72/Epson-Adjustment-Program/blob/f740f7f77fb16bf04928d8867ed2723e14c6f515/MANUAL_EPSON_RESET.md)

Versión resumida operativa (sin animaciones externas).

## Modelos

L1210 · L3210 · L3250 · L3251 · L3260 · L5290 (RAW)

## Procedimiento (resumen)

1. USB-B directo a PC, impresora encendida, **Ejecutar como administrador**.
2. Preferible: `Doctor-USB.bat` y luego `INICIAR_AdjProg_Win8_10_x64.bat` o el panel moderno.
3. **Select** → modelo exacto → puerto **USB00x** → OK.
4. **Particular Adjustment Mode** → **Waste Ink Pad Counter** → OK.
5. Marca las 3 casillas → **Check** → anota el %.
6. Marca las 3 casillas → **Initialize** → OK → **apaga** la impresora ≥10 s → **Finish**.
7. Enciende y verifica (Check ~0% / luces normales).

## Advertencias

- No es software oficial de Epson.
- Solo reinicia el **contador lógico**; no limpia la almohadilla física.
- No uses Wi‑Fi/WSD para el reset.
- Ver [DISCLAIMER.md](../DISCLAIMER.md) y [SECURITY.md](../../SECURITY.md).

## Otros formatos

PDF / HTML / TXT pueden seguir en la **raíz** del repo por tamaño:

- `Manual_Usuario_Epson_Reset_L1210-L5290.pdf`
- `Manual_Usuario_Epson_Reset.html`
- `Manual_Usuario_Epson_Reset_FULL.txt`

Migrarlos a esta carpeta cuando se limpien o se generen de nuevo.
