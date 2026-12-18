# Validación automatizada en Windows

## Objetivo

Este repositorio dispone de un workflow de GitHub Actions que ejecuta validaciones reales en un runner Windows Server 2022. Sirve para detectar regresiones en la capa de usuario sin requerir que el desarrollador tenga que ejecutar cada prueba manualmente.

Workflow: [Windows validation](../.github/workflows/windows-validation.yml).

## Qué ejecuta

1. Registra la versión de PowerShell y del sistema operativo del runner.
2. Analiza sintácticamente todos los archivos `.ps1` versionados del repositorio, excluyendo carpetas generadas o de dependencias.
3. Ejecuta `tests/Run-AllTests.ps1`, que contiene pruebas de reglas de puertos y estructura del Doctor USB.
4. Valida el XAML del launcher moderno con WPF.
5. Publica los logs como artefacto de GitHub Actions, incluso cuando una prueba falla.

## Qué NO ejecuta

- No inicia `AdjProg.exe` ni `AdjProg_Win10_x64ready.exe`.
- No ejecuta operaciones `Check`, `Initialize` ni escrituras EEPROM.
- No simula ni afirma validar una conexión USB física o una impresora real.
- No empaqueta ni redistribuye el motor binario de terceros.

Estas exclusiones son intencionales: los runners alojados no tienen una impresora Epson conectada y el workflow debe ser seguro, reproducible y no destructivo.

## Cómo usarlo

- En cada Pull Request hacia `main`, GitHub ejecuta las pruebas automáticamente.
- También se ejecuta al hacer push a `main` y a ramas `ci/**`, `fix/**` y `feature/**`.
- Se puede iniciar manualmente desde **Actions → Windows validation → Run workflow**.
- Descarga el artefacto `windows-test-logs` para revisar `powershell-tests.log` y `xaml-tests.log`.

## Pruebas locales

Desde PowerShell en Windows, en la raíz del repositorio:

```powershell
.\tests\Run-AllTests.ps1
.\scripts\analysis\Test-Xaml.ps1
```

El análisis sintáctico puede ejecutarse con:

```powershell
$files = Get-ChildItem -Filter *.ps1 -Recurse -File
foreach ($file in $files) {
  $tokens = $null
  $errors = $null
  [void][System.Management.Automation.Language.Parser]::ParseFile(
    $file.FullName, [ref]$tokens, [ref]$errors
  )
  if ($errors) { $errors }
}
```

## Próximas pruebas que requieren hardware

Las pruebas de enumeración USB real, selección de impresora, lectura de contador y validación de apagado deben realizarse en una máquina Windows física con impresora compatible. No deben formar parte del CI alojado ni automatizar un reset real sin una autorización y un dispositivo de prueba dedicados.
