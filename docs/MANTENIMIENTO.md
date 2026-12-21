# Mantenimiento después de reiniciar el contador

**Reiniciar el contador de almohadillas no limpia ni cambia las almohadillas.** Solo pone en cero un número en la memoria de la impresora.
Si las almohadillas (o la caja de mantenimiento) están saturadas, la tinta puede gotear dentro y debajo del equipo.

Desde la capa **v2.4.0** el aviso aparece en tres lugares:

1. **Doctor USB** (sección 8), cada vez que se ejecuta, también con `-Quick` (`Doctor-USB.ps1 -Lang en` para inglés).
2. **Al terminar un reinicio con EWR** (`Invoke-EWR.ps1 -Action Reset`): registra la fecha del reinicio y muestra el aviso.
3. **Menú `EWR-Reset.bat`, opción 11**: ver recordatorios y registrar tareas hechas.

## Plan por defecto (`maintenance/schedule.json`)

| Tarea | Cada… (lo que ocurra primero) | Notas |
|---|---|---|
| Revisar almohadillas / caja de mantenimiento | 3000 páginas o 90 días, y **siempre tras un reinicio de contador** | Inspección con la impresora apagada |
| Alineación del cabezal | 2000 páginas o 90 días | También si las líneas salen desalineadas o tras mover la impresora |
| Prueba de inyectores | 500 páginas o 30 días | Las limpiezas de cabezal gastan tinta que va a las almohadillas |
| Limpieza de rodillos de papel | 5000 páginas o 180 días | Paño sin pelusa apenas húmedo, sin solventes, equipo apagado y desconectado |
| Rodillos del alimentador (ADF) | 5000 páginas o 180 días | Solo modelos con alimentador (`-HasAdf`) |

"Páginas" = impresiones + copias. **Son recomendaciones generales y conservadoras de esta capa, no cifras oficiales de Epson**;
el uso real cambia los plazos. Edite `maintenance/schedule.json` para ajustarlas y consulte el manual de su modelo.

## Cómo registrar lo que hizo

```powershell
# Ver recordatorios
powershell -File scripts\runtime\Maintenance.ps1
# Registrar una tarea (y opcionalmente el contador de páginas del panel o de `Invoke-EWR -Action Info`)
powershell -File scripts\runtime\Maintenance.ps1 -Action Record -Task head_alignment -Pages 12850
powershell -File scripts\runtime\Maintenance.ps1 -Action Record -Task all
# Actualizar solo el contador de páginas
powershell -File scripts\runtime\Maintenance.ps1 -Action Status -Pages 13400
```

Los registros se guardan en `%LOCALAPPDATA%\EpsonReset\maintenance.json` (fuera de la carpeta de instalación, no requiere administrador).
Tareas válidas: `pad_check`, `head_alignment`, `nozzle_check`, `feed_rollers`, `adf_rollers`, `all`, `counter_reset`.
