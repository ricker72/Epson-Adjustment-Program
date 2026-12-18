# Wizard del Panel Moderno — diseño v2.2

Flujo guiado inspirado en buenas prácticas de verificación (lectura → acción → confirmación → apagado → re-check), manteniendo el **motor AdjProg RAW 1.0.1.1** y la **capa** como orquestador.

## Objetivo

Reducir errores de USB/WSD, modelo incorrecto y “Initialize sin apagar”, y dejar un **log de sesión** útil para issues.

## Pasos del wizard

| # | Id | Título | Qué hace el panel | Bloquea avance si… |
|---|:---|:---|:---|:---|
| 0 | `welcome` | Bienvenida | Aviso legal corto + “solo contador lógico” | — |
| 1 | `usb` | USB y puerto | Llama lógica tipo Doctor: VID_04B8, cola `USB00x`, flag WSD/TCP | Sin Epson USB **y** usuario no fuerza “continuar igual” |
| 2 | `model` | Modelo | Combo L1210…L5290; sugiere desde nombre de cola | Modelo vacío |
| 3 | `preflight` | Pre-vuelo | Admin, motor presente, compat WIN7RTM, selective suspend off | Falta EXE/DLL o admin rechazado al lanzar |
| 4 | `launch` | Lanzar motor | Start-Process AdjProg; checklist en pantalla de lo que hacer **dentro** de AdjProg | — |
| 5 | `in_adjprog` | Dentro de AdjProg | Instrucciones fijas: Select → modelo → Particular → Waste → Check → Initialize | Usuario confirma “ya hice Initialize” |
| 6 | `power` | Apagar impresora | Cuenta atrás / checklist 10 s apagada | Usuario no marca “ya la apagué y volví a encender” |
| 7 | `verify` | Verificar | Re-diagnóstico USB + recordatorio de **Check** otra vez en AdjProg (debe ~0%) | Opcional: usuario elige OK / falló / no sé |
| 8 | `done` | Resumen | Log de sesión, exportar `.txt`, enlace a Issue | — |

## Estados de UI por paso

```
[●] actual   [✓] hecho   [ ] pendiente   [!] advertencia
```

- Barra lateral o superior con los 9 pasos.
- Botones: **Atrás** | **Continuar** | **Saltar (bajo riesgo)** solo donde aplique (p. ej. USB).
- Panel derecho: estado vivo (impresora, puerto, motor, admin) + log append-only.

## Checklist mostrada en paso `in_adjprog`

1. Select → **modelo exacto** (L3250 ≠ L3251) → puerto **USB00x** → OK  
2. Particular Adjustment Mode → **Waste Ink Pad Counter** → OK  
3. Marcar las **3 casillas** → **Check** → anotar %  
4. Marcar las 3 casillas → **Initialize** → OK  
5. **Apagar** la impresora (botón físico) → **Finish** en AdjProg  

## Log de sesión (archivo)

Ruta sugerida: `%TEMP%\EpsonReset-session-yyyyMMdd-HHmmss.txt` o `logs\` junto al panel.

Contenido mínimo:

```
Epson Reset session
layer: 2.2.0
motor: RAW 1.0.1.1 / AdjProg_Win10_x64ready.exe
windows: ...
admin: yes/no
model_selected: L3250
usb_vid04b8: yes
port: USB001
printer_name: EPSON L3250 Series
verdict_port: Correct|FailNetwork|Unknown
steps: usb=ok model=ok launch=ok power=confirmed verify=ok
user_notes: ...
```

## Relación con epson_print_conf (sin fusionar código)

| Idea de ellos | Cómo la aplica este wizard |
|:---|:---|
| Leer antes de escribir | Paso USB + “Check” antes de Initialize |
| Verificar después | Paso `verify` + segundo Check |
| Power cycle | Paso `power` obligatorio en el flujo |
| Temporal vs permanente | Nota: AdjProg = permanente (EEPROM); temporal no expuesto |
| Commit extra (0x100) | Documentado solo; lo hace el motor AdjProg en estos modelos |

## No objetivos del wizard v2.2

- No reimplementar EEPROM por SNMP/USB open-source.
- No sustituir diálogos MFC de AdjProg.
- No reset “en un clic” sin pasar por el motor.

## Implementación

- UI: `AdjProg_Modern_Launcher.ps1` (WPF) — wizard real multipaso.
- Helpers de puerto: reutilizar reglas de `tests/PortRules.ps1` (copiadas o dot-sourced).
- Lanzador: `ABRIR_Panel_Moderno_v2.bat` sin cambios de contrato.
