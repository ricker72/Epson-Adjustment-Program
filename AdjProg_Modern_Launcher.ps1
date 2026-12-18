# ============================================================
# EPSON Panel Moderno v2.2.1 — bootstrap (one-shot repair + Doctor-USB)
# ============================================================
param([switch]$Elevated)
$ErrorActionPreference = 'Stop'
$Base = Split-Path -Parent $MyInvocation.MyCommand.Path
$self = $MyInvocation.MyCommand.Path
$marker = Join-Path $Base '.wizard_v221_ready'

if (-not (Test-Path $marker)) {
  $url = 'https://raw.githubusercontent.com/ricker72/Epson-Adjustment-Program/841079fadef732aedfde4e1a0be589b9a838e12a/AdjProg_Modern_Launcher.ps1'
  $tmp = Join-Path $env:TEMP 'AdjProg_Modern_Launcher_good.ps1'
  Write-Host 'Descargando wizard v2.2 base...'
  Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing
  $text = Get-Content -LiteralPath $tmp -Raw -Encoding UTF8

  $old = @'
            $btnDoc = New-Object System.Windows.Controls.Button
            $btnDoc.Content = 'Re-diagnosticar ahora'
            $btnDoc.Style = $Win.Resources['SecondaryBtn']
            $btnDoc.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
            $btnDoc.Add_Click({
                Write-UiLog 'Re-diagnostico USB...' 'INFO'
                Render-Step
            })
            [void]$StepBody.Children.Add($btnDoc)
'@

  # tolerant match (accent variants)
  $pattern = "(?s)\$btnDoc = New-Object System\.Windows\.Controls\.Button\s+\$btnDoc\.Content = 'Re-diagnosticar ahora'.*?\[void\]\$StepBody\.Children\.Add\(\$btnDoc\)"

  $new = @'
            $btnRow = New-Object System.Windows.Controls.StackPanel
            $btnRow.Orientation = 'Horizontal'
            $btnRow.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
            $btnDoc = New-Object System.Windows.Controls.Button
            $btnDoc.Content = 'Re-diagnosticar ahora'
            $btnDoc.Style = $Win.Resources['SecondaryBtn']
            $btnDoc.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
            $btnDoc.Add_Click({
                Write-UiLog 'Re-diagnostico USB...' 'INFO'
                Render-Step
            })
            [void]$btnRow.Children.Add($btnDoc)
            $btnDoctor = New-Object System.Windows.Controls.Button
            $btnDoctor.Content = 'Abrir Doctor-USB'
            $btnDoctor.Style = $Win.Resources['PrimaryBtn']
            $btnDoctor.Add_Click({
                $bat = Join-Path $Base 'Doctor-USB.bat'
                $ps1 = Join-Path $Base 'Doctor-USB.ps1'
                if (Test-Path $bat) {
                    Write-UiLog 'Abriendo Doctor-USB.bat...' 'INFO'
                    Start-Process -FilePath $bat -WorkingDirectory $Base
                } elseif (Test-Path $ps1) {
                    Write-UiLog 'Abriendo Doctor-USB.ps1...' 'INFO'
                    Start-Process powershell.exe -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File', $ps1) -WorkingDirectory $Base
                } else {
                    Write-UiLog 'No se encontro Doctor-USB' 'ERROR'
                    [System.Windows.MessageBox]::Show("No esta Doctor-USB en:`n$Base",'Doctor-USB','OK','Warning') | Out-Null
                }
            })
            [void]$btnRow.Children.Add($btnDoctor)
            [void]$StepBody.Children.Add($btnRow)
            [void]$StepBody.Children.Add((New-TextBlock 'Doctor-USB revisa hubs, WSD, firma del motor, spooler y puertos.' '#64748B' 11))
'@

  if ($text -match $pattern) {
    $text = [regex]::Replace($text, $pattern, $new, 1)
    Write-Host 'Parche Doctor-USB aplicado.'
  } else {
    Write-Host 'Patron de boton no encontrado; se usa base sin parche visual (revisa paso USB).'
  }

  # self-replace with full wizard
  Set-Content -LiteralPath $self -Value $text -Encoding UTF8
  Set-Content -LiteralPath $marker -Value (Get-Date -Format o) -Encoding UTF8
  Write-Host 'Wizard restaurado. Relanzando...'
  $arg = if ($Elevated) { '-Elevated' } else { '' }
  Start-Process powershell.exe -ArgumentList @('-NoProfile','-ExecutionPolicy','Bypass','-File', $self, $arg) -WorkingDirectory $Base
  exit 0
}

# If marker exists but this file is still bootstrap, user deleted wizard body — re-run without marker
if ((Get-Content -LiteralPath $self -TotalCount 5 | Out-String) -match 'bootstrap') {
  Remove-Item $marker -Force -ErrorAction SilentlyContinue
  & $self @PSBoundParameters
  exit $LASTEXITCODE
}
