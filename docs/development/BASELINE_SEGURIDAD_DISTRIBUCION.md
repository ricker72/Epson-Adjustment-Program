# Baseline de seguridad, respaldo y distribución

> **Fase:** 0 — Baseline y contratos de trabajo  
> **Estado:** baseline documental capturado; ejecución de pruebas Windows pendiente  
> **Repositorio:** ricker72/Epson-Adjustment-Program  
> **Rama auditada:** main  
> **Commit base:** e493300e9e9cfd735cee9d44c0f1a6520242e608  
> **Fecha de corte:** 18 de diciembre de 2026  
> **Uso:** evidencia inicial. No autoriza distribución de componentes de terceros ni sustituye las pruebas de las fases posteriores.

---

## 1. Resultado ejecutivo

Se inspeccionó el árbol completo de main, metadatos del repositorio, documentación, lanzadores, scripts de runtime/build, instaladores, versiones, pruebas, releases y activos binarios.

| Indicador | Resultado observado |
|---|---:|
| Archivos rastreados (blobs) | 96 |
| Tamaño total de blobs | 32,075,677 bytes |
| Activos binarios/paquetes (EXE, DLL, ZIP, PDF, ICO, PNG, PYC y backup) | 14 entradas |
| Tamaño combinado de esas 14 entradas | 31,907,486 bytes (30.43 MiB) |
| Contenidos Git únicos entre esas entradas | 12 |
| Pares de DLL con contenido idéntico | 2 pares |
| Releases publicados | 0 |
| Workflow runs encontrados | 0 |
| Suites PowerShell ejecutadas durante esta captura | 0 — entorno de auditoría sin PowerShell |
| Autorizaciones de redistribución de AdjProg documentadas en el repositorio | No encontradas |
| Estado del gate de distribución de terceros | BLOQUEADO hasta resolver procedencia y derechos |

**Conclusión:** existe suficiente evidencia para priorizar riesgos y preparar la Fase 1, pero no para declarar la Fase 0 completamente cerrada: el baseline de ejecución de las suites PowerShell todavía requiere un runner Windows. Los hashes de esta captura sí se calcularon sobre los bytes descargados de GitHub y se contrastaron con los tamaños del árbol Git.

## 2. Identidad del repositorio y punto de partida

| Campo | Valor |
|---|---|
| Repositorio | ricker72/Epson-Adjustment-Program |
| ID de repositorio | 1424251059 |
| Rama predeterminada | main |
| Commit de main | e493300e9e9cfd735cee9d44c0f1a6520242e608 |
| Fecha de commit | 2026-12-18T07:17:16Z |
| Mensaje del commit | fix(tools): ensure repo_paths import works when running scripts from repo root |
| Tamaño reportado por GitHub | 21,229 KB (metadato de repositorio; no equivale al total de blobs de este inventario) |
| Visibilidad | Pública |
| Permisos de conexión usados en la auditoría | lectura y escritura de repositorio |

Referencias:
- [Commit base](https://github.com/ricker72/Epson-Adjustment-Program/commit/e493300e9e9cfd735cee9d44c0f1a6520242e608)
- [Árbol main](https://github.com/ricker72/Epson-Adjustment-Program/tree/main)

## 3. Inventario de binarios, paquetes y activos

### 3.1 Método de cálculo

1. Se obtuvo el contenido de cada activo mediante la API de contenidos de GitHub en representación Base64.
2. Se decodificaron los bytes del archivo y se calculó SHA-256.
3. Se contrastó el tamaño decodificado con el tamaño del blob en el árbol Git.
4. El cálculo SHA-256 se verificó internamente con los vectores conocidos de prueba abc y cadena vacía.
5. El SHA-1 de blob Git se conserva como identificador de contenido del árbol, pero no se presenta como sustituto de SHA-256.

**Limitación:** esto acredita identidad de bytes en el snapshot auditado. No acredita autoría, legitimidad, ausencia de malware, firma Authenticode ni permiso legal de redistribución.

### 3.2 Inventario detallado

| Ruta | Bytes | SHA-256 | Clasificación inicial |
|---|---:|---|---|
| AdjProg.exe | 3,977,216 | 94dafe56a688bfcff189234e5f6956f52048d0b75d8246a09d2f3d14a75ee1a7 | Motor de terceros; derechos no acreditados |
| AdjProg.exe.bak_20261018_033859 | 3,977,216 | d84963eaa1eb379e0fc6e1b85158c3597c999dc8ab816c1108058a99708c3aa8 | Backup binario rastreado; retirar del paquete y evaluar limpieza histórica |
| AdjProg_Win10_x64ready.exe | 3,981,312 | 3421666bc727f10c7d3965454eef285b41bdc007106599a032dc1c73f0f46804 | Motor parcheado externamente; derechos no acreditados |
| apdadrv.dll | 102,400 | f2277c9f1f477a6bd06b4645bd818e241ce8352395b4d67bab87583aaebd36fd | DLL de terceros; derechos no acreditados |
| StrGene.dll | 88,064 | 8e731f4d1dddb9a46031f3d863425c62bfd16dd755925d42fa6d5f707b27f6d6 | DLL de terceros; derechos no acreditados |
| EpsonReset-v2.0.0-Win8-10-11-USB.zip | 2,507,967 | ff436826369d4441b3b20d050123a51d98ce25faae620328e2f7dbe2937207a2 | Paquete rastreado; contenido y derechos deben inventariarse antes de publicar |
| Manual_Usuario_Epson_Reset_L1210-L5290.pdf | 9,299 | 86c4a41d66d29d7ef0dc98289b8e94b6ffdf7525c05401acb73b4e2b4f1a9d05 | Documento binario; autoría/licencia debe quedar explícita |
| Motores/SC-T5475/Epson_T5475.ico | 17,484 | c40c3a9d428857816c2dd742b464430f687fadcc1c81777f1e6f49a4fe5fbb3d | Recurso de interfaz; autoría/licencia por documentar |
| Motores/SC-T5475/Epson_T5475.png | 2,859 | a910f12fc1c1c76ac51c90e93d603471db63a912167619930f41c478ec2602d5 | Recurso de interfaz; autoría/licencia por documentar |
| Motores/SC-T5475/Manual_SC-T5475_cpd58955.pdf | 4,552,866 | d3704291218600218f878c57d95d7564a24665082a52485e8321435215d43d8f | Manual Epson de tercero; no asumir permiso de redistribución |
| Motores/SC-T5475/StrGene.dll | 88,064 | 8e731f4d1dddb9a46031f3d863425c62bfd16dd755925d42fa6d5f707b27f6d6 | Copia exacta del DLL en raíz |
| Motores/SC-T5475/T5475_Reset_Studio.exe | 12,487,647 | 409044b6e726b0199409edbabd36c6eefc1ad7c212e7bad3e61541691848589c | Binario del kit SC-T5475; autoría/licencia/procedencia por acreditar |
| Motores/SC-T5475/apdadrv.dll | 102,400 | f2277c9f1f477a6bd06b4645bd818e241ce8352395b4d67bab87583aaebd36fd | Copia exacta del DLL en raíz |
| __pycache__/AdjProg_Modern.cpython-314.pyc | 12,692 | af69d72df9915d82beb9f1fb602dea2a59f72aaba1e40c59b891ae7d393edf67 | Artefacto generado; no debe versionarse |

### 3.3 Duplicados y observaciones

- apdadrv.dll de raíz y Motores/SC-T5475/apdadrv.dll comparten el mismo Git blob SHA y SHA-256.
- StrGene.dll de raíz y Motores/SC-T5475/StrGene.dll comparten el mismo Git blob SHA y SHA-256.
- AdjProg.exe y AdjProg.exe.bak_20261018_033859 tienen el mismo tamaño, pero SHA-256 distinto. No deben tratarse como copias idénticas.
- AdjProg_Win10_x64ready.exe tiene tamaño/hash diferente de AdjProg.exe; debe tratarse como artefacto distinto y su proceso de modificación debe documentarse.
- El ZIP está en la raíz y la regla de .gitignore para EpsonReset-v*.zip está comentada.
- .gitignore excluye __pycache__/ y *.py[cod], pero el .pyc sigue rastreado porque ignorar un patrón no elimina un archivo ya versionado.

**Decisión de baseline:** los activos que no sean inequívocamente propios y licenciados se clasifican provisionalmente como license-unknown o third-party-no-redistribution-evidence. No publicar ninguno hasta tener prueba suficiente de derechos.

### 3.4 Estado de procedencia y firma

| Verificación | Estado |
|---|---|
| SHA-256 | Calculado para las 14 entradas anteriores |
| Tamaños vs Git tree | Coinciden |
| Firma Authenticode de EXE/DLL | No determinada; requiere Get-AuthenticodeSignature/signtool en Windows |
| Editor/origen original del motor | No acreditado en los metadatos versionados |
| Fecha y cadena de adquisición de cada binario | No documentadas de forma suficiente |
| Derechos de redistribución de AdjProg y DLL | No se encontró autorización explícita en el repositorio |
| Escaneo Defender/antimalware | No ejecutado; no hay resultado verificable que publicar |
| SBOM/licencias de terceros | No existe inventario consolidado |

## 4. Estructura, rutas y archivos rastreados

### 4.1 Resumen de estructura

El árbol tiene 96 blobs en 32,075,677 bytes y contiene las carpetas docs/, scripts/, tests/, tools/python/, motor/, layer/ y Motores/SC-T5475/.

La separación conceptual motor/capa ya aparece en docs/ARCHITECTURE.md, motor/VERSION.json, layer/VERSION.json y LICENSE. La separación física no está completa: el motor EcoTank y varios activos continúan en la raíz.

### 4.2 Reglas de ignore vs archivos rastreados

.gitignore incluye:

- __pycache__/
- *.py[cod]
- *.bak
- *.bak_*
- dist/
- logs/

Sin embargo, el árbol de main contiene:
- __pycache__/AdjProg_Modern.cpython-314.pyc
- AdjProg.exe.bak_20261018_033859

Esto confirma que esas reglas no se aplicaron para retirar los blobs existentes del índice. La regla EpsonReset-v*.zip sigue comentada, por lo que el ZIP continúa versionado.

### 4.3 Estructura documentada desactualizada

docs/STRUCTURE.md describe como pendientes algunos movimientos ya reflejados en el árbol:
- herramientas Python bajo tools/python/;
- scripts bajo scripts/runtime/, scripts/build/ y scripts/analysis/.

La guía todavía indica como pendientes mover *.py de parcheo a tools/python/, mientras tools/python/ ya contiene esas herramientas. La documentación debe reflejar el árbol real antes de mover más archivos.

## 5. Matriz de dependencias de instaladores y lanzadores

| Componente | Dependencia observada | Riesgo |
|---|---|---|
| Doctor-USB.ps1 en raíz | Es un shim hacia scripts/runtime/Doctor-USB.ps1 | No contiene la lógica que algunas pruebas buscan |
| INSTALAR_EpsonReset.bat | Copia el shim Doctor-USB.ps1 y Doctor-USB.bat, pero no instala toda la estructura scripts/runtime/ | Doctor instalado puede no encontrar su destino |
| EpsonReset.iss | Incluye Doctor-USB.ps1 desde raíz y no empaqueta la carpeta de runtime completa | Mismo problema de dependencia incompleta en Inno Setup |
| Verificar-Instalacion.ps1 en raíz | Shim al script bajo scripts/runtime/ | Mantener destino junto con el shim si se instala |
| scripts/runtime/Verificar-Instalacion.ps1 | Resuelve el repositorio buscando AdjProg*.exe y usa Get-PnpDevice/Get-Printer | Mezcla verificación de archivos con presencia de hardware; no es un verificador de paquete aislado |
| scripts/build/Build-Zip.ps1 | Crea la lista de archivos y filtra con Where-Object { Test-Path $_ } | Un archivo obligatorio ausente puede omitirse sin detener el empaquetado |
| AdjProg_Modern_Launcher.ps1 | Bootstrap descarga otro launcher desde raw.githubusercontent.com a un commit fijado y se sustituye | No verifica SHA-256 del archivo descargado y depende de red en el arranque |
| INICIAR_AdjProg_Win8_10_x64.bat | Cambia capas de compatibilidad en registro y llama Unblock-File | Modifica el equipo y elimina Mark of the Web sin un gate explícito de integridad |
| scripts/runtime/Doctor-USB.ps1 | Ejecuta Unblock-File para los componentes; cambia suspensión selectiva y reinicia Spooler durante el flujo | Diagnóstico tiene efectos secundarios no claramente aislados por -Fix |
| AdjProg_Modern_Launcher.ps1 (wizard completo referenciado) | Aplica compatibilidad, intenta cambiar energía y registra sesión bajo logs/ relativo a la instalación | La ubicación actual de logs no corresponde al diseño futuro en ProgramData |
| scripts/build/Firmar-Setup.ps1 | Genera certificado autofirmado, tiene opción para instalarlo en Root/TrustedPublisher y selecciona EXE del motor para firmar | Mezcla identidad de la capa con binarios de terceros y confianza local |

Rutas fuente:
- [Instalador BAT](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/INSTALAR_EpsonReset.bat)
- [Inno Setup](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/EpsonReset.iss)
- [Build ZIP](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/scripts/build/Build-Zip.ps1)
- [Doctor runtime](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/scripts/runtime/Doctor-USB.ps1)
- [Verifier runtime](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/scripts/runtime/Verificar-Instalacion.ps1)
- [Launcher bootstrap](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/AdjProg_Modern_Launcher.ps1)

## 6. Versiones, licencias y Releases

### 6.1 Versiones observadas

| Fuente | Valor observado |
|---|---|
| layer/VERSION.json | 2.2.0 |
| motor/VERSION.json | RAW 1.0.1.1 |
| EpsonReset.iss | 2.0.0 |
| INSTALAR_EpsonReset.bat | 2.0.0 |
| Nombre del ZIP rastreado | EpsonReset-v2.0.0-Win8-10-11-USB.zip |
| Encabezado del launcher bootstrap | v2.2.1 |
| Commit del wizard completo fijado en el launcher | 841079fadef732aedfde4e1a0be589b9a838e12a; el script referido anuncia v2.2 |

**Resultado:** metadatos de capa, instalador, ZIP y bootstrap no comparten una fuente única. No modificar la versión en esta fase; la sincronización corresponde a la fase de empaquetado.

### 6.2 Licencias

- LICENSE limita MIT a los trabajos originales del repositorio y excluye expresamente componentes propietarios como AdjProg.exe, AdjProg_Win10_x64ready.exe, apdadrv.dll y StrGene.dll.
- motor/VERSION.json marca el motor proprietary-third-party.
- El repositorio no contiene una autorización explícita de Epson ni un documento de redistribución para estos activos.
- El paquete SC-T5475 incluye un ejecutable, DLL, recursos e instructivos; su procedencia/licencia se debe revisar por separado.
- Los manuales PDF y recursos gráficos necesitan atribución y análisis de derechos propio.

**Gate:** la presencia de un activo en Git no acredita que se pueda redistribuir. No subir binarios a Releases ni conservarlos en un paquete público por el mero hecho de que hoy estén versionados.

### 6.3 Canales de publicación y automatización

| Comprobación | Resultado |
|---|---|
| GET /releases | Lista vacía ([]) |
| .github/workflows/ en el árbol main | No existe |
| GitHub Actions runs consultados | total_count: 0 |
| Tags | No se declara un resultado: el endpoint de refs/tags no fue recuperable con la conexión usada |

No hay un flujo CI/Releases existente que pueda usarse para obtener el baseline de pruebas.

## 7. Baseline de pruebas

### 7.1 Disponibilidad del entorno

El entorno de ejecución usado para esta auditoría es Linux. Se comprobó la disponibilidad de ejecutables locales:

| Herramienta | Estado |
|---|---|
| pwsh | No instalado |
| powershell | No instalado |
| python3 | Disponible |
| sha256sum | Disponible |
| unzip | Disponible |

Por tanto, no se pudo ejecutar tests/Run-AllTests.ps1, Test-PortDetection.ps1, Test-DoctorUSB.ps1 ni scripts/analysis/Test-Xaml.ps1. No se debe marcar ninguna de estas suites como aprobada.

### 7.2 Inspección estática de suites

| Suite/archivo | Observación de baseline | Estado |
|---|---|---|
| tests/Run-AllTests.ps1 | Incluye Test-PortDetection.ps1 y Test-DoctorUSB.ps1; si una suite falta, escribe [SKIP] y continúa sin incrementar el contador de fallos | Riesgo confirmado por lectura |
| tests/Test-PortDetection.ps1 | Prueba reglas puras de USB/WSD/modelos a través de tests/PortRules.ps1; no necesita impresora física según su diseño | No ejecutada |
| tests/Test-DoctorUSB.ps1 | Lee Doctor-USB.ps1 desde la raíz y busca en el contenido reglas que hoy residen en scripts/runtime/Doctor-USB.ps1 | Desalineación confirmada por inspección |
| scripts/analysis/Test-Xaml.ps1 | Existe fuera de Run-AllTests.ps1; no se ejecuta desde el entry point actual | No ejecutada / no integrada |
| scripts/build/Check-Readme.ps1 | No figura en el listado de suites de Run-AllTests.ps1 | No ejecutada / no integrada |

Test-DoctorUSB.ps1 busca en el shim raíz las cadenas AdjProg_Win10_x64ready.exe, apdadrv.dll, StrGene.dll, VID_04B8, WSD|TCP y ^USB. El shim solo contiene el parámetro, la ruta al runtime y la invocación del destino. Por lectura estática, esas seis aserciones de contenido no coinciden con el shim actual; las comprobaciones de -Quick y -Fix sí aparecen en el parámetro del shim. **Esto es una predicción estática, no un resultado de ejecución.**

### 7.3 Resultado formal

- Suites ejecutadas: **0**.
- Suites aprobadas: **no determinado**.
- Suites fallidas en ejecución: **no determinado**.
- Suites omitidas por el runner: **no se observó una ejecución**.
- Fallos probables por desalineación estática: **6 aserciones de contenido en Test-DoctorUSB.ps1**.
- CI histórico para este commit: **sin runs disponibles**.

**Acción requerida para cerrar Fase 0:** ejecutar las suites en una máquina o runner Windows compatible, guardar la salida íntegra y confirmar el número real de PASS/FAIL/SKIP. No corregir los tests durante esa captura; los arreglos corresponden a una fase posterior.

## 8. Hallazgos priorizados y evidencia requerida

| ID | Hallazgo | Riesgo | Evidencia | Fase que lo debe resolver |
|---|---|---|---|---|
| B0-01 | EXE/DLL/ZIP y backup dentro del historial | Alto: tamaño, superficie de distribución y licencias | Árbol y tabla SHA-256 | F1/F2/F3/F7 |
| B0-02 | No hay prueba de derechos suficientes para distribuir AdjProg | Crítico para Release | LICENSE y motor/VERSION.json | F2 |
| B0-03 | .pyc y .bak siguen rastreados aunque estén ignorados | Medio | Árbol Git vs .gitignore | F1; historial F7 |
| B0-04 | Runtime Doctor no viaja completo con los instaladores | Alto: función instalada incompleta | BAT, Inno, shim y destino runtime | F3 |
| B0-05 | Empaquetador omite archivos faltantes en vez de fallar | Alto: paquete incompleto | Where-Object { Test-Path $_ } | F3 |
| B0-06 | Launcher descarga/sustituye código sin validar hash | Alto: integridad/cadena de suministro | URL raw y Invoke-WebRequest en launcher | F2 |
| B0-07 | Unblock-File y cambios de sistema automáticos | Alto: procedencia y efectos laterales | Launcher, Doctor y BAT | F2 |
| B0-08 | Script de firma autofirma e incluye EXE de terceros | Alto: atribución/confianza engañosa | Firmar-Setup.ps1 | F2 |
| B0-09 | Versiones no sincronizadas | Medio: trazabilidad de release | VERSION.json, Inno, BAT, ZIP, bootstrap | F3 |
| B0-10 | Pruebas inspeccionan shim en lugar del runtime y permiten SKIP verde | Alto: señal CI falsa | Test-DoctorUSB.ps1, Run-AllTests.ps1 | F1/F6 |
| B0-11 | No hay CI ni Releases | Alto: sin gate repetible de publicación | Árbol, runs y releases | F6 |
| B0-12 | El log del wizard vive junto a la instalación/logs y solo registra datos limitados | Medio: ubicación, trazabilidad e integridad | Wizard y doc de diseño | F5 |
| B0-13 | La capacidad EEPROM se infiere de cadenas del binario, no de pruebas por modelo | Crítico para backup fiable | strings_interesantes.txt | F4 |
| B0-14 | Kit SC-T5475 comparte DLL y convive en el repositorio EcoTank | Medio: riesgo de mezcla de paquetes | Motores/SC-T5475/ y hashes duplicados | F1/F3 |

## 9. Inventario inicial de rutas y contratos

| Ruta | Estado | Contrato/observación |
|---|---|---|
| Doctor-USB.bat | Entrada usuario | Llama scripts/runtime/Doctor-USB.ps1 |
| ABRIR_Panel_Moderno_v2.bat | Entrada usuario | Llama AdjProg_Modern_Launcher.ps1 en la raíz |
| INSTALAR_EpsonReset.bat | Instalador | Copia runtime incompleto según layout actual |
| INICIAR_AdjProg_Win8_10_x64.bat | Lanzador motor | Configura registro/compatibilidad y desbloquea archivos |
| Doctor-USB.ps1 | Shim | Redirige a scripts/runtime/Doctor-USB.ps1 |
| Verificar-Instalacion.ps1 | Shim | Redirige a scripts/runtime/Verificar-Instalacion.ps1 |
| Build-Zip.ps1 | Shim | Redirige a scripts/build/Build-Zip.ps1 |
| Firmar-Setup.ps1 | Shim | Redirige a scripts/build/Firmar-Setup.ps1 |
| tools/python/ | Desarrollo | Herramientas de inspección y parcheo PE |
| Motores/SC-T5475/ | Paquete separado | No mezclar con artefactos EcoTank |

## 10. Bloqueos y tareas para cerrar Fase 0

### Bloqueos

1. No existe un intérprete PowerShell local.
2. No hay workflows ni ejecuciones históricas de Actions que aporten la salida de tests para el commit auditado.
3. No se pudo ejecutar Get-AuthenticodeSignature, signtool ni Microsoft Defender desde este entorno.
4. No se encontró en el repositorio evidencia documental suficiente para aprobar la redistribución de los binarios del motor.

### Tareas restantes de Fase 0

- [ ] Ejecutar tests/Run-AllTests.ps1 en Windows contra el commit base indicado.
- [ ] Guardar salida completa de cada suite, incluyendo códigos de salida y conteo PASS/FAIL/SKIP.
- [ ] Ejecutar scripts/analysis/Test-Xaml.ps1 y registrar el resultado por separado.
- [ ] Obtener estado Authenticode de cada EXE/DLL con PowerShell/SignTool.
- [ ] Registrar el origen, fecha de adquisición y evidencia de derechos de los activos de terceros.
- [ ] Confirmar con el responsable del paquete SC-T5475 qué componentes son propios y cuáles de terceros.
- [ ] Repetir el inventario si main cambia antes del cierre.

### Criterio de cierre

La Fase 0 podrá marcarse como completa cuando se adjunten resultados reales de las pruebas Windows y se haya clasificado cada activo con procedencia/estado de licencia, sin confundir “no se encontró evidencia” con “existe autorización”.

**No iniciar Fase 1 ni abrir una PR de implementación basada en supuestos de tests hasta que el baseline de Windows quede adjunto y revisado.**

---

## 11. Fuentes revisadas

- [README.md](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/README.md)
- [LICENSE](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/LICENSE)
- [SECURITY.md](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/SECURITY.md)
- [docs/STRUCTURE.md](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/docs/STRUCTURE.md)
- [docs/ARCHITECTURE.md](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/docs/ARCHITECTURE.md)
- [motor/VERSION.json](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/motor/VERSION.json)
- [layer/VERSION.json](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/layer/VERSION.json)
- [tests/Run-AllTests.ps1](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/tests/Run-AllTests.ps1)
- [tests/Test-DoctorUSB.ps1](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/tests/Test-DoctorUSB.ps1)
- [tests/Test-PortDetection.ps1](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/tests/Test-PortDetection.ps1)
- [docs/WIZARD_PANEL_MODERNO.md](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/docs/WIZARD_PANEL_MODERNO.md)
- [strings_interesantes.txt](https://github.com/ricker72/Epson-Adjustment-Program/blob/main/strings_interesantes.txt)

Este documento contiene observaciones del snapshot auditado, no una certificación de seguridad ni un análisis dinámico de ejecutables.
