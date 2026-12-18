# ============================================================
# EPSON Adjustment Program - Panel Moderno v2.2
# Wizard guiado | capa v2.2 | motor RAW 1.0.1.1 | @Ricker
# ============================================================
param([switch]$Elevated)

$ErrorActionPreference = 'SilentlyContinue'
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

$Base = Split-Path -Parent $MyInvocation.MyCommand.Path
$ExePar = Join-Path $Base 'AdjProg_Win10_x64ready.exe'
$ExeOri = Join-Path $Base 'AdjProg.exe'
$LayerVersion = '2.2.0'
$MotorId = 'RAW 1.0.1.1'
$Models = @('L1210', 'L3210', 'L3250', 'L3251', 'L3260', 'L5290')

# Session state
$script:Step = 0
$script:SelectedModel = $null
$script:SessionId = Get-Date -Format 'yyyyMMdd-HHmmss'
$script:SessionLog = New-Object System.Collections.Generic.List[string]
$script:ForceUsb = $false
$script:PowerConfirmed = $false
$script:VerifyResult = $null  # ok | fail | unknown

# ------------------ Port rules (aligned with tests/PortRules.ps1) ------------------
function Test-IsUsbPrinterPort {
    param([string]$PortName)
    return [bool]($PortName -match '^USB\d*$')
}
function Test-IsNetworkOrWsdPort {
    param([string]$PortName)
    return [bool]($PortName -match 'WSD|TCP|IP_|EP7E|Red|Network|WLAN|Wi-?Fi')
}
function Get-PortVerdict {
    param([string]$PortName)
    if (-not $PortName) { return 'Unknown' }
    if (Test-IsUsbPrinterPort $PortName) { return 'Correct' }
    if (Test-IsNetworkOrWsdPort $PortName) { return 'FailNetwork' }
    return 'Unknown'
}

# ------------------ Utils ------------------
function Get-Target {
    if (Test-Path $ExePar) { return $ExePar }
    return $ExeOri
}
function Is-Admin {
    return ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
}
function Get-EpsonStatus {
    $eps = Get-PnpDevice | Where-Object { $_.InstanceId -match 'VID_04B8' }
    $okEps = @($eps | Where-Object { $_.Status -eq 'OK' })
    $pr = @(Get-Printer | Where-Object { $_.Name -match 'Epson|L1210|L3210|L3250|L3251|L3260|L5290|ET-|L3|L5' -and $_.PortName -match '^USB' })
    $allPr = @(Get-Printer | Where-Object { $_.Name -match 'Epson|L1210|L3210|L3250|L3251|L3260|L5290' })
    $port = if ($pr.Count -gt 0) { $pr[0].PortName } elseif ($allPr.Count -gt 0) { $allPr[0].PortName } else { $null }
    $suggested = $null
    if ($pr.Count -gt 0) {
        $n = $pr[0].Name -replace 'EPSON\s+', '' -replace '\s+Series', ''
        foreach ($m in $Models) { if ($n -match $m) { $suggested = $m; break } }
    }
    return [PSCustomObject]@{
        HasUsbDevice     = ($okEps.Count -gt 0)
        UsbDevices       = $okEps
        HasUsbPrinter    = ($pr.Count -gt 0)
        PrintersUSB      = $pr
        AllEpsonPrinters = $allPr
        SuggestedModel   = $suggested
        PortName         = $port
        PortVerdict      = (Get-PortVerdict $port)
    }
}
function Set-CompatFlags {
    param($Target)
    $k = 'HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers'
    if (-not (Test-Path $k)) { New-Item $k -Force | Out-Null }
    $value = 'WIN7RTM HIGHDPIAWARE RUNASADMIN DISABLEDXMAXIMIZEDWINDOWEDMODE DISABLEFULLSCREENOPTIMIZATIONS DPIUNAWARE'
    Set-ItemProperty $k -Name $Target -Value $value -Force
    try { Unblock-File $Target } catch {}
}
function Add-Session {
    param([string]$Line)
    $script:SessionLog.Add(("{0}  {1}" -f (Get-Date -Format 'HH:mm:ss'), $Line))
}
function Write-UiLog {
    param([string]$Message, [string]$Level = 'INFO')
    $timestamp = Get-Date -Format 'HH:mm:ss'
    $prefix = switch ($Level) {
        'OK'    { '[OK] ' }
        'WARN'  { '[!!] ' }
        'ERROR' { '[XX] ' }
        default { '' }
    }
    $script:LogBox.AppendText("[$timestamp] $prefix$Message`r`n")
    $script:LogBox.ScrollToEnd()
    Add-Session "$Level $Message"
}
function Save-SessionFile {
    $dir = Join-Path $Base 'logs'
    if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    $path = Join-Path $dir ("EpsonReset-session-{0}.txt" -f $script:SessionId)
    $status = Get-EpsonStatus
    $lines = @(
        'Epson Reset session',
        "layer: $LayerVersion",
        "motor: $MotorId / $(Split-Path (Get-Target) -Leaf)",
        "windows: $([Environment]::OSVersion.VersionString)",
        "admin: $(Is-Admin)",
        "model_selected: $($script:SelectedModel)",
        "usb_vid04b8: $($status.HasUsbDevice)",
        "port: $($status.PortName)",
        "port_verdict: $($status.PortVerdict)",
        "printer_name: $(if ($status.PrintersUSB.Count) { $status.PrintersUSB[0].Name } else { '-' })",
        "power_confirmed: $($script:PowerConfirmed)",
        "verify_result: $($script:VerifyResult)",
        '--- log ---'
    ) + $script:SessionLog
    $lines | Set-Content -Path $path -Encoding UTF8
    return $path
}

$StepTitles = @(
    'Bienvenida',
    'USB y puerto',
    'Modelo',
    'Pre-vuelo',
    'Lanzar motor',
    'Dentro de AdjProg',
    'Apagar impresora',
    'Verificar',
    'Resumen'
)

# ------------------ XAML ------------------
[xml]$Xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="EPSON Reset  •  Wizard v2.2  •  @Ricker"
        Width="1020" Height="720" MinWidth="960" MinHeight="640"
        Background="#0F1115" WindowStartupLocation="CenterScreen"
        FontFamily="Segoe UI">

  <Window.Resources>
    <Style TargetType="Button" x:Key="PrimaryBtn">
      <Setter Property="Background" Value="#3B82F6"/>
      <Setter Property="Foreground" Value="White"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="Padding" Value="14,10"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True">
          <Setter Property="Background" Value="#2563EB"/>
        </Trigger>
      </Style.Triggers>
    </Style>
    <Style TargetType="Button" x:Key="SecondaryBtn">
      <Setter Property="Background" Value="#1E293B"/>
      <Setter Property="Foreground" Value="#E2E8F0"/>
      <Setter Property="Padding" Value="12,8"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template">
        <Setter.Value>
          <ControlTemplate TargetType="Button">
            <Border Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
              <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
          </ControlTemplate>
        </Setter.Value>
      </Setter>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True">
          <Setter Property="Background" Value="#334155"/>
        </Trigger>
      </Style.Triggers>
    </Style>
    <Style TargetType="Border" x:Key="Card">
      <Setter Property="Background" Value="#1A1F2B"/>
      <Setter Property="CornerRadius" Value="12"/>
      <Setter Property="Padding" Value="18"/>
    </Style>
  </Window.Resources>

  <Grid Margin="18">
    <Grid.RowDefinitions>
      <RowDefinition Height="Auto"/>
      <RowDefinition Height="*"/>
      <RowDefinition Height="Auto"/>
    </Grid.RowDefinitions>

    <!-- HEADER -->
    <DockPanel Grid.Row="0" Margin="0,0,0,12">
      <StackPanel>
        <TextBlock Text="EPSON Reset — Wizard guiado" FontSize="24" FontWeight="Bold" Foreground="#60A5FA"/>
        <TextBlock x:Name="TxtHeaderSub" Text="Capa v2.2 · Motor RAW 1.0.1.1 · Solo contador lógico" Foreground="#64748B" FontSize="12" Margin="0,2,0,0"/>
      </StackPanel>
      <Border DockPanel.Dock="Right" x:Name="StatusBadge" Background="#1E293B" CornerRadius="20" Padding="12,6" VerticalAlignment="Center">
        <TextBlock x:Name="TxtStatusBadge" Text="●  Inicio" Foreground="#94A3B8" FontSize="12"/>
      </Border>
    </DockPanel>

    <Grid Grid.Row="1">
      <Grid.ColumnDefinitions>
        <ColumnDefinition Width="200"/>
        <ColumnDefinition Width="*"/>
        <ColumnDefinition Width="320"/>
      </Grid.ColumnDefinitions>

      <!-- STEP RAIL -->
      <Border Grid.Column="0" Style="{StaticResource Card}" Margin="0,0,10,0" Padding="12">
        <StackPanel x:Name="StepRail"/>
      </Border>

      <!-- MAIN STEP BODY -->
      <Border Grid.Column="1" Style="{StaticResource Card}" Margin="0,0,10,0">
        <Grid>
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
            <RowDefinition Height="Auto"/>
          </Grid.RowDefinitions>
          <StackPanel Margin="0,0,0,12">
            <TextBlock x:Name="TxtStepTitle" Text="" FontSize="18" FontWeight="SemiBold" Foreground="White"/>
            <TextBlock x:Name="TxtStepHint" Text="" Foreground="#94A3B8" FontSize="12" TextWrapping="Wrap" Margin="0,4,0,0"/>
          </StackPanel>
          <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto">
            <StackPanel x:Name="StepBody"/>
          </ScrollViewer>
          <DockPanel Grid.Row="2" Margin="0,16,0,0">
            <Button x:Name="BtnBack" Content="← Atrás" Style="{StaticResource SecondaryBtn}" DockPanel.Dock="Left"/>
            <StackPanel Orientation="Horizontal" HorizontalAlignment="Right">
              <Button x:Name="BtnSkip" Content="Continuar igual" Style="{StaticResource SecondaryBtn}" Margin="0,0,8,0" Visibility="Collapsed"/>
              <Button x:Name="BtnNext" Content="Continuar →" Style="{StaticResource PrimaryBtn}"/>
            </StackPanel>
          </DockPanel>
        </Grid>
      </Border>

      <!-- RIGHT STATUS + LOG -->
      <Border Grid.Column="2" Style="{StaticResource Card}">
        <Grid>
          <Grid.RowDefinitions>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="Auto"/>
            <RowDefinition Height="*"/>
          </Grid.RowDefinitions>
          <TextBlock Text="Estado" FontSize="15" FontWeight="SemiBold" Foreground="White" Margin="0,0,0,10"/>
          <StackPanel Grid.Row="1" Margin="0,0,0,10">
            <Border Background="#0F172A" CornerRadius="8" Padding="10" Margin="0,0,0,6">
              <DockPanel>
                <TextBlock Text="Impresora" Foreground="#94A3B8" FontSize="11"/>
                <TextBlock x:Name="TxtPrinter" Text="—" Foreground="White" FontWeight="SemiBold" HorizontalAlignment="Right" FontSize="12"/>
              </DockPanel>
            </Border>
            <Border Background="#0F172A" CornerRadius="8" Padding="10" Margin="0,0,0,6">
              <DockPanel>
                <TextBlock Text="Puerto" Foreground="#94A3B8" FontSize="11"/>
                <TextBlock x:Name="TxtPort" Text="—" Foreground="White" FontWeight="SemiBold" HorizontalAlignment="Right" FontSize="12"/>
              </DockPanel>
            </Border>
            <Border Background="#0F172A" CornerRadius="8" Padding="10" Margin="0,0,0,6">
              <DockPanel>
                <TextBlock Text="Modelo" Foreground="#94A3B8" FontSize="11"/>
                <TextBlock x:Name="TxtModel" Text="—" Foreground="White" FontWeight="SemiBold" HorizontalAlignment="Right" FontSize="12"/>
              </DockPanel>
            </Border>
            <Border Background="#0F172A" CornerRadius="8" Padding="10">
              <DockPanel>
                <TextBlock Text="Admin / Motor" Foreground="#94A3B8" FontSize="11"/>
                <TextBlock x:Name="TxtAdmin" Text="—" Foreground="White" FontWeight="SemiBold" HorizontalAlignment="Right" FontSize="12"/>
              </DockPanel>
            </Border>
          </StackPanel>
          <Grid Grid.Row="2">
            <Grid.RowDefinitions>
              <RowDefinition Height="Auto"/>
              <RowDefinition Height="*"/>
            </Grid.RowDefinitions>
            <TextBlock Text="Registro de sesión" Foreground="#94A3B8" FontSize="11" Margin="0,0,0,4"/>
            <TextBox x:Name="LogBox" Grid.Row="1" Background="#0B0E14" Foreground="#CBD5E1"
                     FontFamily="Consolas" FontSize="11" IsReadOnly="True" TextWrapping="Wrap"
                     VerticalScrollBarVisibility="Auto" BorderThickness="0" Padding="8"/>
          </Grid>
        </Grid>
      </Border>
    </Grid>

    <DockPanel Grid.Row="2" Margin="0,12,0,0">
      <TextBlock x:Name="TxtFooter" Text="Listo" Foreground="#64748B" FontSize="11" VerticalAlignment="Center"/>
      <Button x:Name="BtnExit" Content="Salir" Style="{StaticResource SecondaryBtn}" DockPanel.Dock="Right" Padding="16,8"/>
    </DockPanel>
  </Grid>
</Window>
"@

$Reader = New-Object System.Xml.XmlNodeReader $Xaml
$Win = [Windows.Markup.XamlReader]::Load($Reader)

$BtnBack = $Win.FindName('BtnBack')
$BtnNext = $Win.FindName('BtnNext')
$BtnSkip = $Win.FindName('BtnSkip')
$BtnExit = $Win.FindName('BtnExit')
$StepRail = $Win.FindName('StepRail')
$StepBody = $Win.FindName('StepBody')
$TxtStepTitle = $Win.FindName('TxtStepTitle')
$TxtStepHint = $Win.FindName('TxtStepHint')
$LogBox = $Win.FindName('LogBox')
$TxtPrinter = $Win.FindName('TxtPrinter')
$TxtPort = $Win.FindName('TxtPort')
$TxtModel = $Win.FindName('TxtModel')
$TxtAdmin = $Win.FindName('TxtAdmin')
$TxtStatusBadge = $Win.FindName('TxtStatusBadge')
$StatusBadge = $Win.FindName('StatusBadge')
$TxtFooter = $Win.FindName('TxtFooter')
$TxtHeaderSub = $Win.FindName('TxtHeaderSub')

# Dynamic controls held for step 2
$script:ModelCombo = $null

function New-TextBlock([string]$Text, [string]$Color = '#E2E8F0', [int]$Size = 13, [string]$Weight = 'Normal', [int]$Wrap = 480) {
    $t = New-Object System.Windows.Controls.TextBlock
    $t.Text = $Text
    $t.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString($Color)
    $t.FontSize = $Size
    $t.FontWeight = $Weight
    $t.TextWrapping = 'Wrap'
    $t.Margin = [System.Windows.Thickness]::new(0, 0, 0, 8)
    return $t
}
function New-CheckLine([string]$Text) {
    return (New-TextBlock "☐  $Text" '#CBD5E1' 13)
}

function Refresh-StatusPanel {
    $status = Get-EpsonStatus
    $target = Get-Target
    $TxtAdmin.Text = "$(if (Is-Admin) {'Sí'} else {'No'}) / $(Split-Path $target -Leaf)"
    $TxtModel.Text = if ($script:SelectedModel) { $script:SelectedModel } else { '—' }
    if ($status.HasUsbPrinter) {
        $TxtPrinter.Text = $status.PrintersUSB[0].Name
        $TxtPort.Text = "$($status.PortName) · $($status.PortVerdict)"
        $TxtStatusBadge.Text = '●  USB OK'
        $TxtStatusBadge.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#22C55E')
        $StatusBadge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#14532D')
    } elseif ($status.HasUsbDevice) {
        $TxtPrinter.Text = 'Epson USB (sin cola USB)'
        $TxtPort.Text = if ($status.PortName) { "$($status.PortName) · $($status.PortVerdict)" } else { '—' }
        $TxtStatusBadge.Text = '●  USB parcial'
        $TxtStatusBadge.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#F59E0B')
        $StatusBadge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#422006')
    } else {
        $TxtPrinter.Text = 'No detectada'
        $TxtPort.Text = '—'
        $TxtStatusBadge.Text = '●  Sin USB'
        $TxtStatusBadge.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#EF4444')
        $StatusBadge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#450A0A')
    }
    $TxtFooter.Text = "v$LayerVersion  |  $MotorId  |  paso $($script:Step + 1)/$($StepTitles.Count)  |  $(Get-Date -Format 'HH:mm')"
}

function Build-StepRail {
    $StepRail.Children.Clear()
    for ($i = 0; $i -lt $StepTitles.Count; $i++) {
        $row = New-Object System.Windows.Controls.DockPanel
        $row.Margin = [System.Windows.Thickness]::new(0, 0, 0, 8)
        $badge = New-Object System.Windows.Controls.Border
        $badge.Width = 22; $badge.Height = 22; $badge.CornerRadius = [System.Windows.CornerRadius]::new(11)
        $badge.Margin = [System.Windows.Thickness]::new(0, 0, 8, 0)
        $badge.VerticalAlignment = 'Center'
        $num = New-Object System.Windows.Controls.TextBlock
        $num.HorizontalAlignment = 'Center'; $num.VerticalAlignment = 'Center'
        $num.FontSize = 11; $num.FontWeight = 'Bold'
        if ($i -lt $script:Step) {
            $badge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#14532D')
            $num.Text = '✓'; $num.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#22C55E')
        } elseif ($i -eq $script:Step) {
            $badge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#3B82F6')
            $num.Text = "$($i + 1)"; $num.Foreground = [System.Windows.Media.Brushes]::White
        } else {
            $badge.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#334155')
            $num.Text = "$($i + 1)"; $num.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#94A3B8')
        }
        $badge.Child = $num
        [void]$row.Children.Add($badge)
        $lab = New-Object System.Windows.Controls.TextBlock
        $lab.Text = $StepTitles[$i]
        $lab.VerticalAlignment = 'Center'
        $lab.FontSize = 12
        if ($i -eq $script:Step) {
            $lab.Foreground = [System.Windows.Media.Brushes]::White
            $lab.FontWeight = 'SemiBold'
        } else {
            $lab.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#94A3B8')
        }
        [void]$row.Children.Add($lab)
        [void]$StepRail.Children.Add($row)
    }
}

function Render-Step {
    $StepBody.Children.Clear()
    $script:ModelCombo = $null
    $BtnSkip.Visibility = 'Collapsed'
    $BtnBack.IsEnabled = ($script:Step -gt 0)
    $BtnNext.Content = if ($script:Step -ge ($StepTitles.Count - 1)) { 'Cerrar' } else { 'Continuar →' }
    $TxtStepTitle.Text = $StepTitles[$script:Step]
    Build-StepRail
    Refresh-StatusPanel

    switch ($script:Step) {
        0 { # welcome
            $TxtStepHint.Text = 'Este asistente prepara el PC y te guía; el reset lo hace el motor AdjProg (terceros).'
            [void]$StepBody.Children.Add((New-TextBlock 'Aviso importante' '#F59E0B' 14 'SemiBold'))
            [void]$StepBody.Children.Add((New-TextBlock "• No es software oficial de Epson.`n• Solo reinicia el contador lógico de la almohadilla. No limpia ni reemplaza la almohadilla física.`n• Uso bajo tu responsabilidad. Un modelo o proceso incorrectos pueden fallar o dañar la EEPROM." '#CBD5E1'))
            [void]$StepBody.Children.Add((New-TextBlock "Capa $LayerVersion (MIT) · Motor $MotorId (no MIT)" '#64748B' 12))
        }
        1 { # usb
            $TxtStepHint.Text = 'Cable USB-B corto a puerto USB 2.0 (negro), sin hub si es posible. Wi‑Fi/WSD no sirve para el reset.'
            $status = Get-EpsonStatus
            if ($status.HasUsbPrinter -and $status.PortVerdict -eq 'Correct') {
                [void]$StepBody.Children.Add((New-TextBlock "USB correcto: $($status.PrintersUSB[0].Name) en $($status.PortName)" '#22C55E' 14 'SemiBold'))
                Write-UiLog "Puerto $($status.PortName) = Correct" 'OK'
            } elseif ($status.PortVerdict -eq 'FailNetwork') {
                [void]$StepBody.Children.Add((New-TextBlock "Puerto de red/WSD detectado: $($status.PortName)" '#EF4444' 14 'SemiBold'))
                [void]$StepBody.Children.Add((New-TextBlock 'Cambia la impresora a un puerto USB00x en Configuración de Windows → Impresoras, o reinstala el driver por USB.' '#FCA5A5'))
                $BtnSkip.Visibility = 'Visible'
                Write-UiLog "Puerto $($status.PortName) = FailNetwork" 'ERROR'
            } elseif ($status.HasUsbDevice) {
                [void]$StepBody.Children.Add((New-TextBlock 'Epson USB vista, pero no hay cola en USB00x.' '#F59E0B' 14 'SemiBold'))
                [void]$StepBody.Children.Add((New-TextBlock 'Enciende la impresora y asegúrate de que Windows cree el puerto USB. Puedes continuar con precaución.' '#FDE68A'))
                $BtnSkip.Visibility = 'Visible'
                Write-UiLog 'USB device sin cola USB00x' 'WARN'
            } else {
                [void]$StepBody.Children.Add((New-TextBlock 'No se detectó Epson VID_04B8 por USB.' '#EF4444' 14 'SemiBold'))
                [void]$StepBody.Children.Add((New-TextBlock 'Conecta USB-B directo, enciende, espera 10 s y pulsa Continuar para reintentar (o Continuar igual).' '#FCA5A5'))
                $BtnSkip.Visibility = 'Visible'
                Write-UiLog 'Sin VID_04B8' 'ERROR'
            }
            $btnDoc = New-Object System.Windows.Controls.Button
            $btnDoc.Content = 'Re-diagnosticar ahora'
            $btnDoc.Style = $Win.Resources['SecondaryBtn']
            $btnDoc.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
            $btnDoc.Add_Click({
                Write-UiLog 'Re-diagnóstico USB...' 'INFO'
                Render-Step
            })
            [void]$StepBody.Children.Add($btnDoc)
        }
        2 { # model
            $TxtStepHint.Text = 'Debe coincidir exactamente con la etiqueta de la impresora. L3250 ≠ L3251.'
            $status = Get-EpsonStatus
            [void]$StepBody.Children.Add((New-TextBlock 'Selecciona el modelo' '#E2E8F0' 13 'SemiBold'))
            $combo = New-Object System.Windows.Controls.ComboBox
            $combo.Height = 36
            foreach ($m in $Models) { [void]$combo.Items.Add($m) }
            if ($script:SelectedModel) { $combo.SelectedItem = $script:SelectedModel }
            elseif ($status.SuggestedModel) {
                $combo.SelectedItem = $status.SuggestedModel
                [void]$StepBody.Children.Add((New-TextBlock "Sugerido por la cola: $($status.SuggestedModel)" '#22C55E' 12))
            }
            $script:ModelCombo = $combo
            [void]$StepBody.Children.Add($combo)
            [void]$StepBody.Children.Add((New-TextBlock 'Si eliges mal el modelo, AdjProg suele mostrar Communication Error.' '#F59E0B' 12))
        }
        3 { # preflight
            $TxtStepHint.Text = 'Comprueba motor, admin y compatibilidad antes de abrir AdjProg.'
            $target = Get-Target
            $ok = $true
            if (Test-Path $target) {
                [void]$StepBody.Children.Add((New-TextBlock "Motor: $(Split-Path $target -Leaf) ($([math]::Round((Get-Item $target).Length/1MB, 2)) MB)" '#22C55E'))
            } else {
                [void]$StepBody.Children.Add((New-TextBlock 'Falta AdjProg.exe / AdjProg_Win10_x64ready.exe' '#EF4444'))
                $ok = $false
            }
            foreach ($dll in @('apdadrv.dll', 'StrGene.dll')) {
                $p = Join-Path $Base $dll
                if (Test-Path $p) {
                    [void]$StepBody.Children.Add((New-TextBlock "$dll OK" '#22C55E' 12))
                } else {
                    [void]$StepBody.Children.Add((New-TextBlock "$dll FALTA" '#EF4444' 12))
                    $ok = $false
                }
            }
            if (Is-Admin) {
                [void]$StepBody.Children.Add((New-TextBlock 'Administrador: sí' '#22C55E'))
            } else {
                [void]$StepBody.Children.Add((New-TextBlock 'Administrador: no — al lanzar se pedirá elevación UAC.' '#F59E0B'))
            }
            Set-CompatFlags $target
            [void]$StepBody.Children.Add((New-TextBlock 'Compatibilidad WIN7RTM + DPI + RunAsAdmin aplicada al EXE.' '#94A3B8' 12))
            try {
                powercfg /SETACVALUEINDEX SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 | Out-Null
                powercfg /SETDCVALUEINDEX SCHEME_CURRENT 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0 | Out-Null
                [void]$StepBody.Children.Add((New-TextBlock 'Suspensión selectiva USB: intento OFF' '#94A3B8' 12))
            } catch {}
            if (-not $ok) {
                Write-UiLog 'Pre-vuelo con archivos faltantes' 'ERROR'
            } else {
                Write-UiLog 'Pre-vuelo OK' 'OK'
            }
        }
        4 { # launch
            $TxtStepHint.Text = "Se abrirá el motor. Modelo elegido: $($script:SelectedModel)"
            [void]$StepBody.Children.Add((New-TextBlock 'Al pulsar Continuar se lanza AdjProg (ventana clásica).' '#E2E8F0'))
            [void]$StepBody.Children.Add((New-TextBlock "En Select elige exactamente: $($script:SelectedModel) y el puerto USB00x." '#60A5FA' 13 'SemiBold'))
            $btnLaunch = New-Object System.Windows.Controls.Button
            $btnLaunch.Content = '🚀  Lanzar AdjProg ahora'
            $btnLaunch.Style = $Win.Resources['PrimaryBtn']
            $btnLaunch.Margin = [System.Windows.Thickness]::new(0, 12, 0, 8)
            $btnLaunch.Add_Click({
                $target = Get-Target
                if (-not (Is-Admin)) {
                    Write-UiLog 'Solicitando UAC...' 'WARN'
                    Start-Process powershell -ArgumentList "-ExecutionPolicy Bypass -File `"$PSCommandPath`" -Elevated" -Verb RunAs
                    return
                }
                Set-CompatFlags $target
                try {
                    Start-Process $target -WorkingDirectory $Base
                    Write-UiLog "Lanzado $(Split-Path $target -Leaf)" 'OK'
                    [System.Windows.MessageBox]::Show("AdjProg abierto.`n`nSelect → $($script:SelectedModel) → puerto USB → OK","Motor","OK","Information") | Out-Null
                } catch {
                    Write-UiLog "Error al lanzar: $_" 'ERROR'
                }
            })
            [void]$StepBody.Children.Add($btnLaunch)
            [void]$StepBody.Children.Add((New-TextBlock 'Cuando AdjProg esté abierto, Continuar para ver la checklist interna.' '#94A3B8' 12))
        }
        5 { # in_adjprog
            $TxtStepHint.Text = 'Sigue este orden dentro de la ventana de AdjProg. No cierres el panel.'
            [void]$StepBody.Children.Add((New-TextBlock "Modelo: $($script:SelectedModel)" '#60A5FA' 14 'SemiBold'))
            [void]$StepBody.Children.Add((New-CheckLine 'Select → modelo exacto → puerto USB00x → OK'))
            [void]$StepBody.Children.Add((New-CheckLine 'Particular Adjustment Mode → Waste Ink Pad Counter → OK'))
            [void]$StepBody.Children.Add((New-CheckLine 'Marca las 3 casillas → Check → anota el %'))
            [void]$StepBody.Children.Add((New-CheckLine 'Marca las 3 casillas → Initialize → OK'))
            [void]$StepBody.Children.Add((New-TextBlock 'Cuando Initialize haya terminado, pulsa Continuar (el siguiente paso es apagar la impresora).' '#F59E0B' 12))
        }
        6 { # power
            $TxtStepHint.Text = 'El apagado físico confirma el contador en la EEPROM. No lo omitas.'
            [void]$StepBody.Children.Add((New-TextBlock '1. En AdjProg, tras Initialize, confirma OK.' '#E2E8F0'))
            [void]$StepBody.Children.Add((New-TextBlock '2. Apaga la impresora con el botón de encendido (no solo standby).' '#E2E8F0'))
            [void]$StepBody.Children.Add((New-TextBlock '3. Espera al menos 10 segundos.' '#E2E8F0'))
            [void]$StepBody.Children.Add((New-TextBlock '4. Enciende de nuevo y espera a que esté lista.' '#E2E8F0'))
            [void]$StepBody.Children.Add((New-TextBlock '5. En AdjProg pulsa Finish si lo pide.' '#E2E8F0'))
            [void]$StepBody.Children.Add((New-TextBlock 'Marca Continuar solo cuando hayas apagado y vuelto a encender.' '#F59E0B' 13 'SemiBold'))
        }
        7 { # verify
            $TxtStepHint.Text = 'Vuelve a Check en AdjProg: el % debería estar cerca de 0. Las luces de error deberían apagarse tras el ciclo de energía.'
            [void]$StepBody.Children.Add((New-TextBlock '¿Cómo quedó el contador / el error?' '#E2E8F0' 13 'SemiBold'))
            $pOk = New-Object System.Windows.Controls.Button
            $pOk.Content = '✓  Check ~0% / error desapareció'
            $pOk.Style = $Win.Resources['PrimaryBtn']
            $pOk.Margin = [System.Windows.Thickness]::new(0, 6, 0, 6)
            $pOk.Add_Click({
                $script:VerifyResult = 'ok'
                Write-UiLog 'Usuario confirma verificación OK' 'OK'
                $script:Step = 8
                Render-Step
            })
            $pFail = New-Object System.Windows.Controls.Button
            $pFail.Content = '✗  Sigue el error o % alto'
            $pFail.Style = $Win.Resources['SecondaryBtn']
            $pFail.Margin = [System.Windows.Thickness]::new(0, 0, 0, 6)
            $pFail.Add_Click({
                $script:VerifyResult = 'fail'
                Write-UiLog 'Usuario reporta verificación FALLIDA' 'ERROR'
                $script:Step = 8
                Render-Step
            })
            $pUn = New-Object System.Windows.Controls.Button
            $pUn.Content = '?  No pude comprobarlo'
            $pUn.Style = $Win.Resources['SecondaryBtn']
            $pUn.Add_Click({
                $script:VerifyResult = 'unknown'
                Write-UiLog 'Verificación no confirmada' 'WARN'
                $script:Step = 8
                Render-Step
            })
            [void]$StepBody.Children.Add($pOk)
            [void]$StepBody.Children.Add($pFail)
            [void]$StepBody.Children.Add($pUn)
            [void]$StepBody.Children.Add((New-TextBlock 'Si falló: modelo exacto, USB00x (no WSD), admin, y Doctor-USB.bat.' '#94A3B8' 12))
        }
        8 { # done
            $TxtStepHint.Text = 'Sesión lista para guardar o adjuntar a un Issue.'
            $vr = switch ($script:VerifyResult) {
                'ok' { 'Éxito reportado' }
                'fail' { 'Falló la verificación' }
                'unknown' { 'Sin confirmación' }
                default { 'No indicado' }
            }
            [void]$StepBody.Children.Add((New-TextBlock $vr $(if ($script:VerifyResult -eq 'ok') {'#22C55E'} else {'#F59E0B'}) 16 'SemiBold'))
            [void]$StepBody.Children.Add((New-TextBlock "Modelo: $($script:SelectedModel)`nMotor: $MotorId`nCapa: $LayerVersion" '#CBD5E1'))
            $path = Save-SessionFile
            [void]$StepBody.Children.Add((New-TextBlock "Log guardado:`n$path" '#94A3B8' 12))
            Write-UiLog "Sesión guardada: $path" 'OK'
            $open = New-Object System.Windows.Controls.Button
            $open.Content = 'Abrir carpeta de logs'
            $open.Style = $Win.Resources['SecondaryBtn']
            $open.Margin = [System.Windows.Thickness]::new(0, 8, 0, 0)
            $open.Add_Click({ Start-Process explorer.exe (Join-Path $Base 'logs') })
            [void]$StepBody.Children.Add($open)
        }
    }
}

function Try-Next {
    switch ($script:Step) {
        1 {
            $status = Get-EpsonStatus
            if (-not $script:ForceUsb -and -not $status.HasUsbDevice -and $status.PortVerdict -ne 'Correct') {
                $r = [System.Windows.MessageBox]::Show(
                    "No hay USB Epson fiable.`n¿Continuar de todas formas?",
                    'USB', 'YesNo', 'Warning')
                if ($r -ne 'Yes') { return }
                $script:ForceUsb = $true
                Write-UiLog 'Usuario forzó avance sin USB OK' 'WARN'
            }
        }
        2 {
            if ($script:ModelCombo -and $script:ModelCombo.SelectedItem) {
                $script:SelectedModel = [string]$script:ModelCombo.SelectedItem
            }
            if (-not $script:SelectedModel) {
                [System.Windows.MessageBox]::Show('Elige un modelo.', 'Modelo', 'OK', 'Warning') | Out-Null
                return
            }
            Write-UiLog "Modelo: $($script:SelectedModel)" 'OK'
            Refresh-StatusPanel
        }
        6 {
            $script:PowerConfirmed = $true
            Write-UiLog 'Apagado/encendido confirmado por usuario' 'OK'
        }
        8 {
            $Win.Close()
            return
        }
    }
    if ($script:Step -lt ($StepTitles.Count - 1)) {
        $script:Step++
        # skip verify buttons path already jumps to 8
        Render-Step
    }
}

$BtnBack.Add_Click({
    if ($script:Step -gt 0) {
        $script:Step--
        Render-Step
    }
})
$BtnNext.Add_Click({ Try-Next })
$BtnSkip.Add_Click({
    $script:ForceUsb = $true
    Write-UiLog 'Continuar igual (USB)' 'WARN'
    $script:Step++
    Render-Step
})
$BtnExit.Add_Click({
    try { Save-SessionFile | Out-Null } catch {}
    $Win.Close()
})

Write-UiLog "Wizard v$LayerVersion iniciado (motor $MotorId)" 'INFO'
Render-Step
[void]$Win.ShowDialog()
