# Integración del motor abierto EWR

Desde la capa **v2.3.0** el proyecto incluye, junto al AdjProg clásico (L1210–L5290), el motor de código abierto
[EWR](https://github.com/RxNaison/Epson-Waste-Reset). Amplía el soporte de 6 a **~1450 modelos** (L, ET, XP, WF, Stylus Photo…)
y funciona por USB o por red (`--ip`).

## Uso rápido (Windows 8/10/11)

1. Doble clic en **`EWR-Reset.bat`**. La primera vez descarga e instala EWR verificando su SHA-256.
2. Conecte la impresora **por USB** y enciéndala.
3. Elija en el menú: `2` detectar → `3` estado (solo lectura) → `4` simulacro → `5` reiniciar.
4. Al terminar, **apague y encienda la impresora con su botón físico**.

El menú existe también en inglés: `EWR-Reset.bat -Lang en`.

## Qué protege esta capa

| Control | Detalle |
|---|---|
| Descarga fijada y verificada | Versión, URL y hashes en `motor/EWR.json`. Si el hash no coincide, no se instala nada. |
| Integridad en cada uso | `Invoke-EWR.ps1` se niega a ejecutar un `ewr.exe` distinto al fijado (salvo `-SkipHashCheck`, bajo su responsabilidad). |
| Simulacro obligatorio | El reinicio siempre ejecuta antes `--dry-run`; si falla, no se escribe nada. |
| Confirmación escrita | Hay que teclear `RESET`. |
| Respaldo y verificación | EWR guarda los bytes originales en `Motores\EWR\backups\` y relee los contadores tras escribir. Se pueden deshacer con la opción 10 (`Restore`). |
| Sin atajos peligrosos | Nunca se usa `--force-yes` ni `--cartridge`; los controles de modelo/errores de EWR siguen activos. |
| No quita Mark-of-the-Web | A diferencia del launcher antiguo, no se ejecuta `Unblock-File`. |

## Comandos directos

```powershell
powershell -File scripts\runtime\Invoke-EWR.ps1 -Action Detect
powershell -File scripts\runtime\Invoke-EWR.ps1 -Action Status -Model L3250
powershell -File scripts\runtime\Invoke-EWR.ps1 -Action Models -Query XP-
powershell -File scripts\runtime\Invoke-EWR.ps1 -Action Reset            # modelo detectado
powershell -File scripts\runtime\Invoke-EWR.ps1 -Action Status -Ip 192.168.1.50
powershell -File scripts\runtime\Export-SupportBundle.ps1                # para reportar errores
```

Sin internet: descargue `EWR-v1.6.2-win.zip` desde la página oficial de releases y use
`scripts\runtime\Get-EWR.ps1 -ZipPath <ruta>`; se verifica igual.

Verificación de procedencia adicional (opcional): `gh attestation verify EWR-v1.6.2-win.zip -R RxNaison/Epson-Waste-Reset`.

## Importante

- Reiniciar el contador **no limpia ni cambia la almohadilla física** (ver [MANTENIMIENTO.md](./MANTENIMIENTO.md): Doctor USB y el reinicio te lo recuerdan). Si está saturada, la tinta puede derramarse: reemplácela o límpiela.
- Algunos modelos recientes bloquean la EEPROM por red: EWR lo indica y no escribe. Use USB.
- Si su impresora no está en la base de datos, EWR ofrece `--find-key`, `--find-addresses` y `--dump` (consulte su README) y el paquete de soporte ayuda a reportarlo.
- Uso bajo su propia responsabilidad; puede afectar la garantía. Ver `DISCLAIMER.md`.

## Actualizar EWR

Cambie `tag`, `asset`, `url` y los tres hashes en `motor/EWR.json` (mismo PR), ejecute `tests/Test-EWR.ps1` y el workflow de Windows.
