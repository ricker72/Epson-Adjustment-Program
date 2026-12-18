# Plan maestro: seguridad, respaldo y distribución limpia

> **Estado:** propuesta técnica lista para revisión  
> **Repositorio:** ricker72/Epson-Adjustment-Program  
> **Rama objetivo:** main  
> **Alcance:** capa de usuario, empaquetado, procedencia de componentes de terceros, respaldos locales y trazabilidad de sesiones.  
> **Regla principal:** ninguna fase puede saltarse sus pruebas ni ampliar silenciosamente su lista de archivos permitidos.

---

## 1. Objetivo

Convertir EpsonReset en una distribución reproducible, verificable y trazable, manteniendo separadas:

1. **Capa de usuario:** lanzadores, wizard, diagnósticos, instalador, documentación y pruebas propias.
2. **Motor de terceros:** ejecutables y DLL del Adjustment Program. No se debe etiquetar ni presentar este componente como software MIT.
3. **Datos locales del usuario:** bitácoras, lecturas registradas y respaldos EEPROM pertenecientes a cada impresora.

El resultado debe permitir identificar qué se distribuyó, de dónde procede cada componente, qué hash tenía al publicarse, qué se instaló, qué operación declaró el usuario y qué respaldo local se generó antes de inicializar contadores.

Este documento es un plan de trabajo, no una autorización para redistribuir binarios propietarios ni una afirmación de que todas las variantes de AdjProg permiten automatizar sus funciones EEPROM.

## 2. Principios no negociables

- **No redistribuir sin derechos comprobados.** La licencia MIT del repositorio solo cubre las contribuciones originales que identifica LICENSE; no concede permisos sobre AdjProg, DLL, instaladores, recursos ni manuales de terceros.
- **No confundir hash con confianza.** SHA-256 demuestra igualdad con una referencia; no demuestra autoría, ausencia de malware, legitimidad ni permiso de distribución.
- **No descargar y ejecutar código sin verificar.** Cualquier descarga necesaria debe estar fijada a una versión/revisión conocida, verificarse contra un manifiesto de confianza y fallar de forma cerrada.
- **No desbloquear archivos automáticamente.** La marca Mark of the Web debe conservarse por defecto. El usuario podrá realizar una acción explícita después de revisar procedencia e integridad.
- **No alterar el motor en tiempo de ejecución.** La capa no debe parchear EXE/DLL, enganchar procesos, leer memoria ni implementar un protocolo USB/EEPROM no documentado.
- **No inventar respaldos.** Un respaldo solo se considera válido cuando el motor lo exportó o el usuario lo seleccionó explícitamente y el archivo pasó las validaciones definidas.
- **No restaurar EEPROM automáticamente.** La restauración queda fuera de este plan; requeriría otro diseño, autorización expresa y validación específica por modelo/revisión de motor.
- **No perder trazabilidad.** Los cambios de motor, capa, instalador y manifiesto deben quedar vinculados a versiones y hashes.
- **No registrar datos sensibles innecesarios.** El número de serie completo no se incluirá en logs ni rutas por defecto.
- **No declarar éxito por omisión.** Una prueba obligatoria ausente, no ejecutada o fallida bloquea la fase y el Release.

## 3. Estado de partida observado

La auditoría estática de main del 18 de diciembre de 2026 encontró lo siguiente. Los hallazgos se deben volver a comprobar al iniciar cada fase porque main puede cambiar.

| Área | Evidencia observada | Consecuencia |
|---|---|---|
| Binarios en raíz | AdjProg.exe, AdjProg_Win10_x64ready.exe, apdadrv.dll, StrGene.dll, AdjProg.exe.bak_20261018_033859 y ZIP de distribución | Código fuente y artefactos de terceros mezclados |
| Carpeta temporal | __pycache__/AdjProg_Modern.cpython-314.pyc está versionado aunque .gitignore excluye __pycache__/ | La regla de ignore no elimina archivos ya rastreados |
| Scripts | Hay herramientas en tools/python/, scripts en scripts/{runtime,build,analysis} y shims en raíz | Migración incompleta y riesgo de rutas incompatibles |
| Instalación | Los instaladores incluyen el shim Doctor-USB.ps1, pero no necesariamente scripts/runtime/Doctor-USB.ps1 | El Doctor puede fallar después de instalar |
| Empaquetado | Build-Zip.ps1 filtra archivos inexistentes con Where-Object { Test-Path $_ } | Puede producir un ZIP incompleto sin fallar |
| Verificación | Verificar-Instalacion.ps1 busca el motor en la raíz y comprueba el USB físico | Mezcla verificación del paquete con diagnóstico de hardware |
| Descarga | El bootstrap del launcher descarga una versión del wizard desde una URL raw.githubusercontent.com fijada a un commit y reemplaza el archivo local, sin verificar el contenido con SHA-256 | Riesgo de integridad y dependencia de red durante el inicio |
| Mark of the Web | El launcher y Doctor llaman a Unblock-File | Se elimina automáticamente una señal de procedencia de Windows |
| Firma | Firmar-Setup.ps1 genera certificado autofirmado e incluye opción para instalarlo en Root y TrustedPublisher; intenta firmar también binarios del motor | Se confunden identidad de la capa, firma del producto y firma del tercero |
| Versiones | layer/VERSION.json declara 2.2.0; EpsonReset.iss, el instalador BAT y el ZIP existente declaran 2.0.0; el bootstrap indica 2.2.1 | Metadatos de publicación no sincronizados |
| Tests | Test-DoctorUSB.ps1 inspecciona el shim de raíz como si fuera el script completo; Run-AllTests.ps1 permite [SKIP] y aun así puede informar éxito | La suite no demuestra que las rutas instaladas funcionen |
| Releases | La consulta del endpoint de Releases devolvió una lista vacía durante la auditoría | No hay un canal formal publicado que cierre el flujo de distribución |
| EEPROM | strings_interesantes.txt contiene referencias a EEPROM dump, Backup EEPROM data now y EEPROM Data Copy | Son indicios de funciones del motor, no una interfaz automatizable validada |

### 3.1 Archivos y componentes que requieren atención

**Motor EcoTank L1210–L5290:**
- AdjProg.exe
- AdjProg_Win10_x64ready.exe
- apdadrv.dll
- StrGene.dll
- AdjProg.exe.bak_*
- EpsonReset-v*.zip

**Herramientas de desarrollo:**
- analisis_pe.py
- check_pe_full.py
- parche_win8_10_x64.py
- patch_texto_opcionB.py
- analisis_recursos.py
- analyze_adjprog.ps1
- embed_manifest.py
- herramientas equivalentes de inspección/parcheo PE

**Entradas de usuario que deben conservar un contrato estable mientras se migra:**
- INSTALAR_EpsonReset.bat
- ABRIR_Panel_Moderno_v2.bat
- Doctor-USB.bat
- INICIAR_AdjProg_Win8_10_x64.bat

**Distribución secundaria:**
- Motores/SC-T5475/ contiene un paquete y binarios diferentes. No debe mezclarse en el instalador EcoTank ni compartir automáticamente sus manifiestos o versiones.

## 4. Arquitectura objetivo

### 4.1 Separación lógica

| Componente | Responsabilidad | Datos/artefactos |
|---|---|---|
| Bootstrap/launcher | Localizar componentes ya instalados, comprobar integridad y abrir el wizard | Sin descargas dinámicas de código |
| Diagnóstico | Consultar Windows, dispositivos y puertos sin modificar el sistema salvo acción explícita | Resultado de preflight |
| Verificación de distribución | Validar manifiesto, hashes, tamaños, versión, archivos obligatorios y firma cuando aplique | Informe de verificación |
| Backup manager | Importar/archivar respaldos producidos por el motor, verificar el archivo y asociarlo a una impresora | Archivo binario + manifiesto |
| Session manager | Crear y cerrar la bitácora de cada operación | JSON estructurado + TXT legible |
| Installer/packager | Ensamblar exclusivamente una lista explícita de archivos autorizados | ZIP/instalador + checksums |
| CI | Ejecutar pruebas sin hardware y bloquear artefactos incompletos | Resultados de Actions |
| Motor | Ejecutar las operaciones que el Adjustment Program soporte | Componente de terceros separado |

### 4.2 Estructura objetivo propuesta

La estructura es una meta gradual; no se deben mover carpetas hasta actualizar todos sus consumidores y pruebas.

~~~text
Epson-Adjustment-Program/
├── README.md
├── LICENSE
├── SECURITY.md
├── THIRD_PARTY_NOTICES.md
├── CHANGELOG.md
├── .gitignore
├── .gitattributes
├── INSTALAR_EpsonReset.bat
├── ABRIR_Panel_Moderno_v2.bat
├── Doctor-USB.bat
├── INICIAR_AdjProg_Win8_10_x64.bat
│
├── docs/
│   ├── architecture/
│   ├── security/
│   ├── manuals/
│   ├── backup/
│   └── development/
│
├── scripts/
│   ├── runtime/
│   ├── build/
│   ├── security/
│   └── analysis/
│
├── src/
│   ├── backup/
│   ├── session/
│   └── distribution/
│
├── tools/
│   └── dev/
│       ├── python/
│       ├── powershell/
│       └── analysis/
│
├── tests/
│   ├── unit/
│   ├── integration/
│   ├── packaging/
│   ├── security/
│   └── fixtures/
│
├── motor/
│   └── VERSION.json
├── layer/
│   └── VERSION.json
│
├── .github/
│   └── workflows/
│
└── dist/                 # local/CI output; ignored by Git
~~~

Los directorios src/ no existen necesariamente en main: solo se crearán cuando las fases de backup y sesión definan contratos, pruebas y consumidores. No introducir una reescritura de lenguaje o framework como parte de esta limpieza. Se conservarán PowerShell, BAT y Python donde ya son la base del proyecto.

### 4.3 Fuente de verdad de versiones

- layer/VERSION.json es la única fuente de versión de la capa.
- motor/VERSION.json identifica el motor sin cambiar su identidad al modificar scripts o manifests externos.
- El instalador, ZIP, README, nombre de Release y manifiesto deben consumir la misma versión de capa.
- No asumir que cambiar el nombre de un EXE parcheado modifica la versión interna del tercero.
- Un cambio de scripts/documentación incrementa la capa; un cambio de binario requiere nueva revisión de procedencia, hash e identificador de motor.

## 5. Plan de ejecución por fases

Cada fase representa una unidad de trabajo independiente. La lista de archivos es una **allowlist**: solo esos archivos pueden crearse, modificarse, moverse o eliminarse en esa fase. Si se descubre que hace falta otro archivo, detenerse, justificarlo y actualizar el alcance antes de tocarlo.

### Fase 0 — Baseline y contratos de trabajo

**Propósito:** establecer el estado exacto del repositorio y convertir supuestos en evidencia antes de modificar archivos.

**Archivos permitidos:**
- PLAN_SEGURIDAD_RESPALDO_DISTRIBUCION.md (este documento, solo para corregir el alcance/allowlist con justificación).
- docs/development/BASELINE_SEGURIDAD_DISTRIBUCION.md (nuevo, evidencia de baseline de esta fase).
- Ningún archivo de runtime, motor o instalador.

**Tareas técnicas:**
1. Registrar SHA del commit base, rama, versión de capa y versión de motor.
2. Enumerar archivos rastreados que sean binarios, backups, paquetes o temporales.
3. Determinar cuáles están ya en el historial; no asumir que .gitignore los elimina.
4. Elaborar inventario de procedencia de EXE/DLL: origen, fecha de adquisición, tamaño, SHA-256, firma Authenticode, editor declarado y evidencia de derechos de redistribución.
5. Registrar dependencias reales de instaladores y lanzadores.
6. Capturar resultados de tests actuales sin corregirlos durante el baseline.
7. Elaborar inventario específico del paquete SC-T5475.

**Pruebas/validación:**
- Inventario reproducible de árbol y archivos binarios.
- Hashes recalculables desde el mismo archivo.
- Matriz de referencias de rutas entre BAT, PS1, Inno Setup y wizard.
- Estado inicial de todas las suites, incluyendo fallos y skips.

**Criterio de salida:**
- No quedan archivos importantes sin clasificar.
- Cada hallazgo tiene evidencia, ruta y riesgo.
- La fase no se considera terminada si no se conoce qué binarios tienen derechos comprobados de distribución.

**Dependencias:** ninguna.

---

### Fase 1 — Higiene del repositorio y separación de herramientas

**Propósito:** dejar la raíz limitada a documentación, entradas de usuario y metadatos esenciales, sin romper las rutas actuales.

**Archivos permitidos (allowlist):**
- .gitignore
- README.md
- docs/README.md
- docs/STRUCTURE.md
- docs/ARCHITECTURE.md
- scripts/README.md
- tools/python/README.md
- tools/dev/ (nueva estructura)
- tools/python/ (movimientos controlados)
- tools/analysis/ o tools/dev/analysis/ (solo si el inventario justifica la ubicación)
- analisis_pe.py
- check_pe_full.py
- parche_win8_10_x64.py
- patch_texto_opcionB.py
- analisis_recursos.py
- analyze_adjprog.ps1
- embed_manifest.py
- __pycache__/ (eliminar archivos rastreados)
- strings_interesantes.txt (si se decide conservarlo, moverlo a documentación interna de desarrollo y marcarlo como análisis no normativo)
- shims Python de raíz que deban mantenerse durante compatibilidad (solo para actualizar su destino)
- Motores/SC-T5475/README.md o índice de documentación del paquete (sin modificar binarios)

**Tareas técnicas:**
1. Mover ingeniería inversa/inspección/patching a tools/dev/; separar análisis de runtime.
2. Retirar .pyc, __pycache__, salidas temporales y copias locales del repositorio actual.
3. Mantener los BAT de usuario en la raíz y comprobar que su contrato no cambie.
4. Si se conserva un shim temporal, debe fallar con un mensaje claro cuando no encuentre el destino; nunca duplicar lógica.
5. Actualizar imports, repo_paths.py, referencias de manuales y rutas relativas.
6. Separar los recursos del paquete SC-T5475 de la distribución EcoTank mediante documentación e inventario; no eliminarlo ni redistribuirlo aquí.
7. Actualizar docs/STRUCTURE.md para describir el árbol real, no un objetivo futuro.

**Pruebas/validación:**
- Ejecutar cada herramienta Python desde la raíz y desde su propia carpeta.
- Ejecutar python -m compileall sobre herramientas propias.
- Verificar que no haya imports a rutas antiguas.
- Ejecutar BAT de entrada en entorno Windows de pruebas o validar sus destinos con tests estáticos.
- Buscar artefactos temporales rastreados y comprobar que .gitignore previene nuevas incorporaciones.
- Comprobar que las referencias documentales locales resuelven.

**Criterio de salida:**
- La raíz solo contiene lo permitido por la estructura documentada.
- No se rompe ningún lanzador soportado.
- No hay .pyc, __pycache__ ni dumps temporales rastreados.
- Todas las herramientas movidas tienen rutas e instrucciones de ejecución actualizadas.

**Dependencias:** Fase 0.

---

### Fase 2 — Procedencia, integridad y política de seguridad

**Propósito:** asegurar que cada componente tenga origen identificable y que no se ejecute contenido descargado o manipulado sin validación.

**Archivos permitidos (allowlist):**
- SECURITY.md
- LICENSE (solo aclaraciones sobre el alcance, sin cambiar la licencia de terceros)
- THIRD_PARTY_NOTICES.md (nuevo)
- motor/VERSION.json
- layer/VERSION.json (solo metadatos si se necesitan)
- scripts/runtime/Verificar-Instalacion.ps1
- scripts/runtime/Doctor-USB.ps1
- AdjProg_Modern_Launcher.ps1
- scripts/security/ (nuevo)
- tests/security/ (nuevo)
- tests/fixtures/security/ (nuevos fixtures inofensivos)
- SECURITY_BASELINE.md (solo si la fase necesita un inventario versionado; preferir THIRD_PARTY_NOTICES)

**Tareas técnicas:**

#### 2.1 Inventario de terceros
1. Crear una entrada por cada EXE/DLL/driver/manual redistribuido.
2. Registrar nombre, versión identificada, función, procedencia, URL o medio de adquisición, fecha, SHA-256, firma Authenticode y estado de derechos.
3. Clasificar cada componente: project-authored, third-party-redistributable, user-supplied-only, license-unknown o prohibited-from-release.
4. Bloquear Releases si hay componentes license-unknown o sin autorización suficiente.
5. No afirmar que un componente es seguro porque no tiene detecciones o porque su hash coincide.

#### 2.2 Manifiesto de distribución
Crear un manifiesto versionado, por ejemplo release-manifest.json, con:
- schema_version
- versión de capa y motor
- versión/tag de Release
- nombre, ruta relativa, tamaño y SHA-256 de cada activo
- origen/procedencia y categoría de licencia de cada componente
- modelos que cubre el paquete
- fecha UTC de generación
- identificador del commit de la capa
- información de firma, cuando exista

No incluir rutas absolutas del equipo de build, seriales ni datos privados.

#### 2.3 Verificador
1. Implementar una función reutilizable para comprobar la existencia y el hash de todos los archivos obligatorios.
2. Comparar tamaño y SHA-256 con el manifiesto.
3. Validar estructura JSON y versión del esquema.
4. Comprobar que no existan rutas absolutas, .., rutas duplicadas ni entradas fuera de la raíz del paquete.
5. Devolver códigos de salida diferenciados: manifiesto ausente, archivo ausente, hash incorrecto, versión incompatible y firma no válida/no disponible.
6. No ejecutar el binario si falla una validación obligatoria.
7. Separar estado de firma: Valid, NotSigned, HashMismatch, UnknownError. Una firma ausente de un tercero no debe convertirse en “válida”; debe mostrarse como tal.

#### 2.4 Descargas y Mark of the Web
1. Eliminar el bootstrap que se descarga y sustituye a sí mismo.
2. Distribuir el wizard completo en el paquete o mediante instalador validado.
3. Si existe descarga de actualizaciones, fijar tag/release y validar el hash contra un manifiesto autenticado antes de ejecutar.
4. Evitar Invoke-Expression, ejecución desde IEX, DownloadString o equivalentes.
5. Retirar Unblock-File automático de launcher, Doctor e instalador.
6. Si se ofrece desbloqueo, hacerlo mediante botón/acción explícita tras mostrar origen, hash y advertencia; registrar la decisión.

#### 2.5 Firma
1. No firmar ni alterar AdjProg ni DLL de terceros con el certificado de la capa.
2. Eliminar del flujo público la instalación automática de certificado autofirmado en Root/TrustedPublisher.
3. Firmar únicamente binarios y scripts propios cuando exista certificado válido y custodia adecuada de la clave.
4. Si no hay certificado comercial/confiable, declarar que la capa no está firmada; no simular reputación de SmartScreen.
5. No guardar certificados privados, PFX, contraseñas o claves en GitHub.

**Pruebas/validación:**
- Hash correcto → verificación aprobada.
- Un byte modificado → rechazo.
- Archivo obligatorio ausente → rechazo.
- Manifiesto malformado o con ruta ../ → rechazo.
- Componente desconocido o licencia sin resolver → Release bloqueado.
- Firma ausente → estado explícito, nunca Valid.
- Confirmar que launcher y Doctor no eliminan Mark of the Web silenciosamente.
- Escanear estáticamente los scripts para detectar ejecución remota sin verificación.
- Confirmar que el proceso no firma EXE/DLL de terceros.

**Criterio de salida:**
- Se puede verificar el contenido completo de un paquete.
- Ningún fallo de integridad permite abrir el motor.
- Cada tercero tiene procedencia y estado de derechos documentados.
- Las firmas de la capa no se presentan como firmas del motor.

**Dependencias:** Fase 0; Fase 1 para rutas finales.

---

### Fase 3 — Instalador y empaquetado reproducible

**Propósito:** producir el mismo conjunto de archivos en ZIP e instalador, sin dependencias ocultas ni paquetes parciales.

**Archivos permitidos (allowlist):**
- scripts/build/Build-Zip.ps1
- EpsonReset.iss
- INSTALAR_EpsonReset.bat
- Build-Zip.ps1 (shim, solo si continúa soportado)
- scripts/runtime/Verificar-Instalacion.ps1
- scripts/runtime/Doctor-USB.ps1 (solo para cerrar dependencias instaladas)
- layer/VERSION.json
- motor/VERSION.json
- README.md
- CHANGELOG.md (nuevo)
- scripts/build/ (helpers nuevos de manifiesto/paquete)
- tests/packaging/ (nuevo)
- .gitignore (solo reglas de salida, si se necesita)

**Tareas técnicas:**
1. Definir un único inventario de archivos requeridos y opcionales que comparta ZIP e Inno Setup.
2. Antes de comprimir, detener el build si falta cualquier archivo requerido.
3. Fallar si el paquete contiene archivos no permitidos, temporales, backups o duplicados.
4. No incluir binarios del motor salvo que la Fase 2 haya confirmado derechos de redistribución.
5. Si el motor no puede redistribuirse legalmente, ofrecer un flujo documentado de provisión local por el usuario, con validación de versión/hash y sin descargarlo desde espejos no autorizados.
6. Copiar la estructura completa de runtime requerida; no instalar shims sin sus destinos.
7. Corregir EpsonReset.iss para que sus rutas correspondan a la estructura de staging real.
8. Añadir validación post-instalación que compruebe dependencias instaladas, no impresoras conectadas.
9. Separar verificación del paquete del diagnóstico físico USB.
10. Generar el ZIP en dist/ y mantenerlo fuera de Git.
11. Generar SHA256SUMS.txt y release-manifest.json después del empaquetado.
12. Sincronizar AppVersion, nombre de setup, ZIP, metadatos y Release con layer/VERSION.json.
13. Registrar lista de archivos y hashes también como artefacto de CI.

**Pruebas/validación:**
- Build con staging completo → ZIP y setup creados.
- Quitar un archivo obligatorio → build falla con ruta y razón.
- Incluir un archivo extra no permitido → build falla.
- Comparar listas de contenido ZIP/instalador → mismas dependencias funcionales.
- Instalar en Windows limpio sin checkout del repositorio.
- Ejecutar launcher, Doctor y verificador desde la carpeta instalada.
- Desinstalar y confirmar que no se borran logs/backups del usuario.
- Verificar que no se crea ni instala un certificado Root autofirmado.
- Recalcular SHA-256 de cada activo publicado y compararlo con manifiesto.

**Criterio de salida:**
- Un paquete completo puede instalarse sin la carpeta del repositorio.
- Todos los archivos requeridos existen y son verificables.
- Las versiones publicadas coinciden con layer/VERSION.json.
- La instalación no ejecuta descargas imprevistas ni elimina datos del usuario al desinstalar.

**Dependencias:** Fase 1 y Fase 2.

---

### Fase 4 — Capacidad de respaldo EEPROM y archivo seguro

**Propósito:** respaldar los datos EEPROM que el motor pueda exportar de forma soportada, antes de permitir que el usuario continúe con Initialize.

**Archivos permitidos (allowlist):**
- docs/backup/EEPROM_BACKUP_CAPABILITY_MATRIX.md (nuevo)
- docs/backup/BACKUP_FORMAT.md (nuevo)
- src/backup/ (nuevo)
- scripts/backup/ (solo si la implementación final sigue siendo PowerShell)
- tests/unit/backup/ (nuevo)
- tests/integration/backup/ (nuevo)
- tests/fixtures/backup/ (archivos sintéticos, nunca EEPROM real)
- AdjProg_Modern_Launcher.ps1 (solo integración UI, no modificación del motor)
- docs/WIZARD_PANEL_MODERNO.md

**Tareas técnicas:**

#### 4.1 Matriz de capacidades antes de implementar
1. Investigar el flujo visible de EEPROM dump / Backup EEPROM data / EEPROM Data Copy del motor.
2. Verificar manualmente en un entorno de laboratorio qué modelos, revisiones y builds muestran la opción y qué archivo producen.
3. Registrar para cada modelo: estado (verified, not-available, unknown), pasos GUI, extensión, tamaño/estructura observada, limitaciones y evidencia.
4. No inferir compatibilidad con los seis modelos a partir de cadenas del ejecutable.
5. No automatizar clics en coordenadas frágiles, inyección, lectura de memoria o tráfico USB no documentado.

#### 4.2 Contrato de proveedor
Crear una abstracción con operaciones explícitas, por ejemplo:
- GetBackupCapability(model, motorVersion)
- ImportNativeBackup(filePath, printerIdentity)
- ValidateBackup(filePath)
- CreateBackupManifest(filePath, sessionId, printerId)
- ArchiveBackup(filePath, destination)

La primera implementación puede ser **importación asistida**: el usuario genera el respaldo desde la interfaz original y luego selecciona el archivo. No fingir que el wizard lo generó directamente.

#### 4.3 Validación y almacenamiento
1. Aceptar solamente archivos seleccionados por el usuario o generados por una ruta de exportación previamente validada.
2. Validar archivo existente, legible, tamaño mayor que cero y extensión esperada cuando se conozca.
3. Calcular SHA-256 y guardar tamaño, fecha UTC y nombre de archivo original.
4. No modificar el contenido binario ni afirmar que su estructura es válida si solo se ha comprobado su hash.
5. Asociar el backup con modelo, identidad seudónima de impresora, motor, sesión y estado de validación.
6. Copiarlo a un archivo temporal y moverlo atómicamente al destino final.
7. No sobrescribir un backup anterior; crear un nuevo identificador de archivo.
8. No ofrecer restauración automática.
9. Si un modelo no tiene flujo de backup comprobado, permitir registrar backup unavailable y detener Initialize por defecto. Cualquier excepción requerirá decisión explícita y advertencia visible, nunca un bypass silencioso.

#### 4.4 Identidad de impresora
1. Permitir que el usuario introduzca el serial voluntariamente o lo omita.
2. No guardar el serial en claro como nombre de carpeta.
3. Para correlación local estable, derivar un identificador mediante HMAC-SHA-256 con una clave aleatoria local, protegida con DPAPI; no usar un SHA simple de un serial de baja entropía como anonimización fuerte.
4. Permitir identidad manual local si el dispositivo no expone el serial.
5. No enviar identificadores ni respaldos a servicios externos.

**Pruebas/validación:**
- Archivo de fixture válido → importado y hasheado.
- Archivo vacío/inexistente/no legible → rechazado.
- Modificar un byte después de crear manifest → discrepancia detectada.
- Archivo duplicado → no sobrescribe respaldo existente.
- Rutas fuera de %ProgramData%\EpsonReset\backups no se aceptan como destino final.
- Los IDs de impresora no revelan serial en nombre de ruta ni log.
- Cada modelo se mantiene como unknown hasta que tenga validación manual documentada.
- Prueba manual con impresora física y operador responsable, separada de CI.
- No existe un caso de prueba que ejecute Initialize o restaure EEPROM automáticamente.

**Criterio de salida:**
- Existe matriz de capacidades por modelo.
- El sistema puede archivar y verificar un respaldo nativo existente.
- La UI distingue respaldo nativo exportado, respaldo importado, validado por integridad y validado estructuralmente.
- No se permite presentar un archivo arbitrario como respaldo EEPROM válido.

**Dependencias:** Fase 0, Fase 2 y Fase 3 para el flujo de distribución; Fase 4 puede desarrollar su matriz documental en paralelo con Fase 3, pero no integrarse al instalador hasta cumplirla.

---

### Fase 5 — Bitácora por impresora y trazabilidad de sesión

**Propósito:** registrar el proceso de mantenimiento completo, con lecturas antes/después y enlace al respaldo.

**Archivos permitidos (allowlist):**
- src/session/ (nuevo)
- src/backup/ (solo interfaces ya acordadas en Fase 4)
- AdjProg_Modern_Launcher.ps1
- scripts/runtime/Doctor-USB.ps1
- docs/WIZARD_PANEL_MODERNO.md
- docs/backup/BACKUP_FORMAT.md
- tests/unit/session/ (nuevo)
- tests/integration/session/ (nuevo)
- tests/fixtures/session/ (nuevo)
- SECURITY.md (solo para documentar privacidad/retención)

**Tareas técnicas:**

#### 5.1 Ubicación y permisos
Usar:
- %ProgramData%\EpsonReset\logs\
- %ProgramData%\EpsonReset\backups\
- %ProgramData%\EpsonReset\config\

Crear subcarpetas por identificador seudónimo de impresora, no por serial en claro. Aplicar ACL explícitas y probar escritura con el usuario que ejecuta la aplicación. No asumir que una aplicación iniciada sin elevación podrá escribir en cualquier ubicación de ProgramData.

#### 5.2 Datos de una sesión
Registrar al menos:
- schema_version, session_id, fecha de inicio/fin UTC.
- modelo elegido y cómo se identificó (cola, entrada manual o usuario).
- identidad seudónima; serial solo si el usuario eligió expresamente almacenarlo.
- Windows, capa, motor, nombre del ejecutable y hash del motor cuando esté disponible.
- dispositivo USB, puerto, resultado de diagnóstico y permisos requeridos.
- lecturas Check anteriores y posteriores, unidad, nombre exacto del contador y fuente del dato.
- estado de backup, hash, ruta relativa, tamaño y relación con la sesión.
- operación Initialize: iniciada/confirmada/no confirmada; nunca inferir éxito solo por avanzar en el wizard.
- ciclo de apagado/encendido confirmado por usuario.
- verificación final: success, failed, unknown, con notas.
- eventos, advertencias y errores relevantes.

#### 5.3 Captura de lecturas
1. Primero investigar si AdjProg expone salida estructurada o un archivo exportable.
2. Si no existe una interfaz comprobada, permitir captura manual asistida de cada valor mostrado por Check.
3. Etiquetar cada lectura con source: native-export|manual-entry|unknown.
4. Validar formato numérico, unidad y nombre del contador.
5. No escribir porcentajes de ejemplo como si fueran lecturas reales.
6. No prometer “lectura automática” si la UI no tiene acceso verificable al dato.

#### 5.4 Escritura robusta y ciclo de vida
1. Crear el registro inicial antes de iniciar la operación.
2. Escribir de forma atómica y conservar eventos append-only o historial de cambios.
3. En fallos, guardar estado incomplete con razón y último paso.
4. Al cerrar inesperadamente, detectar la sesión incompleta en el siguiente inicio; no marcarla como éxito.
5. No incluir contenido del respaldo EEPROM dentro del JSON; enlazarlo por ruta relativa y SHA-256.
6. Evitar almacenar logs, respaldos o capturas bajo la carpeta de instalación.
7. Proponer retención configurable: logs por defecto 365 días; backups sin eliminación automática. Ninguna limpieza puede borrar respaldos silenciosamente.
8. Ofrecer exportación manual de diagnóstico con redacción de serial/identificadores.

**Pruebas/validación:**
- Sesión completa genera JSON/TXT legibles y válidos.
- Sesión interrumpida queda incomplete.
- Lecturas manuales se distinguen de lecturas nativas.
- No existen valores posteriores ficticios.
- ACL permiten al usuario previsto escribir y bloquean usuarios no autorizados.
- Escritura temporal + movimiento atómico evita JSON truncado.
- Correlación de sesiones por ID de impresora funciona sin serial en claro.
- Exportación redactada elimina serial y rutas locales privadas.
- Desinstalación conserva logs y backups.

**Criterio de salida:**
- Cada sesión se puede reconstruir sin depender de memoria del usuario.
- Lecturas, backup, operación y verificación tienen fuente explícita.
- Una sesión incompleta nunca aparece como exitosa.
- Los datos permanecen locales y protegidos.

**Dependencias:** Fase 4 para el contrato de backup; Fase 2 para identidad, permisos e integridad.

---

### Fase 6 — CI, pruebas y Release verificable

**Propósito:** evitar regresiones y asegurar que ningún paquete incompleto llegue al canal público.

**Archivos permitidos (allowlist):**
- .github/workflows/tests.yml (nuevo)
- .github/workflows/package.yml (nuevo)
- .github/workflows/release.yml (nuevo)
- tests/ (solo suites y fixtures aprobados en fases anteriores)
- scripts/build/
- scripts/security/
- CHANGELOG.md
- README.md
- SECURITY.md
- THIRD_PARTY_NOTICES.md
- layer/VERSION.json
- motor/VERSION.json
- docs/ (índices y procedimientos de release)

**Tareas técnicas:**
1. Crear CI en Windows para pruebas PowerShell y validaciones de paquete.
2. Añadir análisis estático de PowerShell y validación sintáctica de Python.
3. Ejecutar suites unitarias sin impresora ni permisos de administrador.
4. Mantener las pruebas físicas separadas como checklist manual; CI no debe simular hardware real.
5. Hacer fallar el job si falta una suite obligatoria; SKIP no equivale a PASS.
6. Construir staging limpio con archivos exactos, no desde todo el checkout.
7. Generar manifiesto y checksum sobre artefactos finales.
8. Verificar nuevamente el paquete que se va a publicar.
9. Publicar Release únicamente si todas las pruebas requeridas pasan y el inventario legal está aprobado.
10. No incluir tokens, certificados, PFX ni secretos en logs/artefactos.
11. Hacer que el workflow publique borrador o solicite aprobación manual cuando se trate de componentes de terceros.
12. Documentar cómo reproducir localmente la build.

**Pruebas/validación:**
- PR con pruebas fallidas → CI rojo.
- Suite obligatoria ausente → CI rojo.
- Build reproducible en dos ejecuciones con mismo input (comparar lista de activos y hashes; explicar variaciones inevitables del instalador).
- Manifiesto corresponde exactamente al paquete.
- Hash alterado después del build → publicación bloqueada.
- Licencia/permiso de un tercero sin resolver → publicación bloqueada.
- Release contiene notas, versión, manifiesto, checksums y lista de componentes.
- Descarga desde Release y validación en una máquina limpia.

**Criterio de salida:**
- Cada Release está respaldado por CI y artefactos verificables.
- Ningún binario sin procedencia/derechos se incluye.
- El manifiesto publicado coincide con los activos descargables.
- El procedimiento de publicación puede repetirse por otro mantenedor autorizado.

**Dependencias:** Fases 1, 2, 3, 4 y 5.

---

### Fase 7 — Limpieza del historial Git (opcional y separada)

**Propósito:** reducir binarios/backups históricos en Git después de que exista una vía de distribución válida y autorizada.

**Archivos permitidos:**
- Ningún archivo de aplicación en una primera operación.
- Operación Git de reescritura de historial coordinada aparte.
- .gitignore solo en una PR previa o posterior, nunca mezclada de forma confusa con la reescritura.

**Tareas técnicas:**
1. Confirmar que los activos requeridos ya están disponibles por una vía autorizada o que el usuario puede suministrarlos localmente.
2. Crear mirror/backup completo del repositorio, tags, branches, refs e issues/PR metadata que aplique.
3. Identificar blobs exactos a retirar por SHA y ruta; no borrar otros assets históricos sin revisión.
4. Acordar ventana de mantenimiento y comunicar que los clones deberán resincronizar o clonarse de nuevo.
5. Ejecutar git filter-repo en una copia controlada, revisar el resultado y los tamaños.
6. Verificar que la historia nueva ya no contiene los blobs objetivo.
7. Actualizar refs remotas con autorización expresa y plan de recuperación.
8. Mantener checksums y registro de lo retirado para auditoría interna, sin conservar el binario en el nuevo historial.

**Pruebas/validación:**
- Mirror original restaurable.
- Lista de blobs antes/después y tamaños comparados.
- git rev-list --objects --all no presenta los blobs que se debían retirar.
- Tags y ramas esperados están presentes.
- Clon nuevo funciona con las instrucciones oficiales.
- Release y CI no dependen del historial reescrito.

**Criterio de salida:**
- Reducción demostrable del historial sin pérdida de código fuente.
- Existe procedimiento de recuperación.
- La operación no se realiza hasta contar con aprobación explícita.

**Dependencias:** Fases 2 y 3; esta fase es opcional y no bloquea la funcionalidad local si se decide conservar la historia.

## 6. Matriz de dependencias

| Fase | Depende de | Puede avanzar en paralelo |
|---|---|---|
| 0 — Baseline | Ninguna | No |
| 1 — Higiene | 0 | Inventario de capacidades EEPROM puede investigarse en documentación |
| 2 — Seguridad | 0 y rutas de Fase 1 | Matriz legal puede continuar con Fase 3 en documentación |
| 3 — Empaquetado | 1 y 2 | Preparación de fixtures de backup |
| 4 — Backup EEPROM | 0 y contrato de seguridad 2 | Documentación de capacidades puede avanzar mientras se corrige empaquetado |
| 5 — Bitácora | 2 y contrato 4 | Suite de CI inicial, sin integrar Release |
| 6 — CI/Release | 1 a 5 | No; integra y valida el conjunto |
| 7 — Historial | 2 y 3 | No; requiere coordinación |

**Regla de secuencia:** las tareas documentales de una fase posterior pueden investigarse, pero no se integran a runtime ni se declaran terminadas antes de satisfacer sus dependencias.

## 7. Contratos de datos propuestos

### 7.1 Manifiesto de Release

Ejemplo esquemático; los valores reales se generan durante el build:

~~~json
{
  "schema_version": "1.0",
  "release": "EpsonReset-vX.Y.Z",
  "layer_version": "X.Y.Z",
  "motor_id": "RAW 1.0.1.1",
  "source_commit": "<commit-sha>",
  "generated_at_utc": "<ISO-8601>",
  "assets": [
    {
      "path": "EpsonReset-Setup.exe",
      "size": 0,
      "sha256": "<64-hex>",
      "component": "user-layer",
      "license_status": "project-authored"
    }
  ]
}
~~~

No usar este ejemplo como manifiesto real. Los activos del motor deben aparecer únicamente cuando estén aprobados para distribución y con su origen/licencia correspondiente.

### 7.2 Sesión de mantenimiento

~~~json
{
  "schema_version": "1.0",
  "session_id": "<uuid>",
  "started_at_utc": "<ISO-8601>",
  "finished_at_utc": "<ISO-8601-or-null>",
  "printer": {
    "model": "L3250",
    "identity_id": "<local-pseudonymous-id>",
    "serial_stored": false,
    "port": "USB001"
  },
  "software": {
    "layer_version": "X.Y.Z",
    "motor_id": "RAW 1.0.1.1",
    "motor_sha256": "<sha256-or-null>"
  },
  "before": {
    "source": "manual-entry",
    "check_completed": false,
    "counters": []
  },
  "backup": {
    "status": "not-started",
    "relative_path": null,
    "sha256": null,
    "validation": "unknown"
  },
  "initialize": {
    "status": "not-started",
    "user_confirmed": false
  },
  "after": {
    "source": "unknown",
    "check_completed": false,
    "counters": []
  },
  "power_cycle_confirmed": false,
  "final_status": "incomplete"
}
~~~

El esquema final debe documentar tipos, enumeraciones, unidades y campos obligatorios. Una lista vacía no representa un contador en cero.

## 8. Política de datos locales

| Dato | Política |
|---|---|
| Modelo | Guardar |
| Puerto USB | Guardar durante sesión |
| Nombre Windows de impresora | Opcional; redactable al exportar |
| Número de serie | Omitir por defecto; consentimiento explícito para guardar |
| Identificador de impresora | HMAC local con clave protegida por DPAPI |
| Contadores | Guardar valor, unidad, nombre exacto y fuente |
| Backup EEPROM | Guardar local, solo lectura para la app tras archivar |
| Hash del backup | Guardar |
| Rutas absolutas del PC | No exportar por defecto |
| Credenciales/certificados | Nunca guardar en logs |
| Telemetría/nube | No incluir en este plan |

La app no debe enviar logs o respaldos fuera del equipo. Cualquier futura integración remota requerirá un plan de privacidad y consentimiento por separado.

## 9. Matriz de pruebas global

| ID | Área | Prueba obligatoria | Resultado esperado |
|---|---|---|---|
| SEC-01 | Hash | Alterar un byte de un activo | Rechazo |
| SEC-02 | Manifiesto | Archivo requerido ausente | Rechazo |
| SEC-03 | Rutas | Entrada ../ o absoluta | Rechazo |
| SEC-04 | Firma | Binario sin firma | Estado explícito, no Valid |
| SEC-05 | Descarga | Contenido descargado no coincide con hash fijado | No ejecutar |
| SEC-06 | MotW | Inicio normal de launcher | No ejecutar Unblock-File automático |
| PKG-01 | ZIP | Archivo requerido ausente | Build falla |
| PKG-02 | Instalador | Instalación sin checkout del repo | Funciona con sus dependencias |
| PKG-03 | Limpieza | Desinstalar | Logs y backups conservados |
| TST-01 | Suites | Falta una suite requerida | CI falla, no SKIP exitoso |
| BKP-01 | Backup | Importar fixture sintético | Archivo y SHA guardados |
| BKP-02 | Backup | Alterar archivo respaldado | Integridad detecta cambio |
| BKP-03 | Backup | Archivo vacío/no legible | Rechazo |
| BKP-04 | Backup | Modelo sin capacidad probada | Estado unknown; no afirmar respaldo |
| LOG-01 | Sesión | Sesión completa | JSON/TXT completos |
| LOG-02 | Sesión | Cerrar proceso durante flujo | Sesión incomplete |
| LOG-03 | Sesión | Lectura manual | Fuente manual-entry |
| LOG-04 | Privacidad | Exportar informe | Serial/rutas privadas redactados |
| DEV-01 | Python | Compilar herramientas propias | Sin errores sintácticos |
| DEV-02 | PowerShell | Análisis estático y parser | Sin errores bloqueantes |
| HW-01 | Hardware | Check/backup en modelo validado | Checklist manual firmada por operador |
| HW-02 | Hardware | Initialize y verificación posterior | Solo entorno de prueba autorizado; evidencia registrada |

Las pruebas HW-* no se simulan en CI. Requieren impresora física de laboratorio, modelo exacto, operador responsable, backup previo y un procedimiento de recuperación aprobado.

## 10. Definition of Done por fase

Una fase solo puede cerrarse cuando:

1. Se modificaron únicamente archivos de su allowlist.
2. Las dependencias de fases anteriores están cerradas.
3. Se ejecutaron todas las pruebas obligatorias aplicables.
4. No existen SKIP silenciosos para pruebas requeridas.
5. Se actualizó la documentación afectada.
6. Se revisó el diff completo y no hay binarios, backups, secretos ni cambios no relacionados.
7. El commit tiene mensaje claro y referencia a la fase.
8. La PR declara explícitamente lo que no se probó (por ejemplo, hardware físico).
9. El responsable confirma los criterios de salida antes de pasar a la siguiente fase.

**No se permite** marcar una fase como completa por haber escrito el código, por compilar o por tener una prueba manual pendiente.

## 11. Estrategia de ramas y Pull Requests

Rama inicial para la implementación:

~~~text
plan/seguridad-respaldo-distribucion
~~~

Ramas recomendadas para las fases de desarrollo, creadas desde main actualizado o desde la rama de integración acordada:

~~~text
hardening/repo-hygiene
security/component-provenance
build/reproducible-packaging
feature/eeprom-backup-archive
feature/printer-session-audit
ci/release-verification
maintenance/git-history-cleanup   # opcional
~~~

Reglas:
- Cada fase se entrega en una PR independiente.
- Una PR no puede modificar archivos fuera de su allowlist.
- No crear una PR de implementación hasta cerrar criterios de salida de la fase anterior.
- Las PR de backup y bitácora deben incluir fixtures sintéticos y no deben requerir una impresora para tests unitarios.
- Las pruebas físicas se adjuntan como checklist/evidencia sin publicar seriales.
- No fusionar automáticamente.
- No reescribir main ni forzar pushes como parte de las fases normales.
- La limpieza de historial siempre requiere una ventana y aprobación independiente.

### Plantilla mínima de PR por fase

~~~markdown
## Fase
## Objetivo
## Archivos modificados (allowlist)
## Dependencias satisfechas
## Cambios realizados
## Pruebas ejecutadas y resultados
## Pruebas no ejecutadas / motivo
## Riesgos y rollback
## Criterios de aceptación
- [ ] Todos los criterios pasan
- [ ] Sin archivos fuera de allowlist
- [ ] Sin secretos ni artefactos no autorizados
- [ ] Documentación actualizada
~~~

## 12. Riesgos y mitigaciones

| Riesgo | Mitigación |
|---|---|
| Derechos insuficientes para distribuir AdjProg | Gate legal antes de Release; alternativa de motor suministrado por usuario |
| Hash publicado junto al archivo y ambos alterados | Firma/autenticación del manifiesto o canal de Release confiable; documentar limitación |
| Backup incorrecto asociado a otra impresora | Identidad seudónima, confirmación del usuario y nunca restaurar automáticamente |
| La opción EEPROM no está disponible en ciertos modelos | Matriz verified/unknown/not-available; no asumir compatibilidad |
| Log expone serial o rutas | Minimización, redacción y exportación privada |
| Instalador elimina datos | Logs/backups fuera de {app} y sin reglas de uninstall para esos directorios |
| Cambio de estructura rompe accesos | Shims temporales y tests de rutas instaladas |
| Historia Git reescrita rompe clones | Fase opcional, mirror y coordinación |
| Falso positivo/negativo de antivirus | No prometer detección cero; publicar hashes, procedencia y resultados fechados cuando existan |
| Firma autofirmada parece certificado comercial | No distribuir confianza Root; separar estado de firma y explicar advertencias |

## 13. Orden recomendado de ejecución

1. Fase 0 — baseline.
2. Fase 1 — higiene y rutas.
3. Fase 2 — seguridad y procedencia.
4. Fase 3 — instalador/paquete.
5. Fase 4 — matriz e importación de backup.
6. Fase 5 — bitácora.
7. Fase 6 — CI y Releases.
8. Fase 7 — limpieza de historial, solo si se aprueba.

La matriz documental de capacidades EEPROM puede empezar durante la Fase 3, pero ninguna función de backup debe bloquear o habilitar Initialize hasta pasar las pruebas por modelo.

## 14. Alcance de esta PR de planificación

Esta PR debe añadir únicamente:

- PLAN_SEGURIDAD_RESPALDO_DISTRIBUCION.md

No debe mover scripts, eliminar binarios, modificar instaladores, cambiar hashes publicados, alterar el motor, crear Releases ni implementar backup/session code. Esas actividades corresponden a las fases futuras y sus respectivas PR.

**Resultado esperado de esta PR:** un plan revisable, específico para el repositorio, con límites de archivos, dependencias y criterios de aceptación antes de iniciar cambios funcionales.
