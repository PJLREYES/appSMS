<# : Instalador del ayudante de WhatsApp - no editar estas lineas
@echo off
setlocal
title Ayudante WhatsApp - Notaria de Ecija - instalador
set "ARG="
if /i "%~1"=="/desinstalar" set "ARG=/desinstalar"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$f='%~f0'; & ([ScriptBlock]::Create([IO.File]::ReadAllText($f, [Text.Encoding]::UTF8))) %ARG%"
echo.
if /i not "%~2"=="/sinpausa" pause
exit /b
#>
# ====================================================================
#  Ayudante de WhatsApp del Generador SMS - Notaria de Ecija
#  Abre el chat del movil indicado y pega la factura en PDF y el texto.
#  NUNCA pulsa Enviar. Solo afecta a este usuario; no pide permisos
#  de administrador ni se queda en marcha.
# ====================================================================
$ErrorActionPreference = 'Stop'
$dir   = Join-Path $env:LOCALAPPDATA 'AppSMSAyudanteWhatsApp'
$guion = Join-Path $dir 'ayudante.ps1'
$clave = 'HKCU:\Software\Classes\notariasms'

Write-Host ''
Write-Host '  AYUDANTE DE WHATSAPP  -  NOTARIA DE ECIJA' -ForegroundColor Yellow
Write-Host '  -----------------------------------------'

if ($args -contains '/desinstalar') {
  if (Test-Path $clave) { Remove-Item $clave -Recurse -Force }
  if (Test-Path $dir)   { Remove-Item $dir -Recurse -Force }
  Write-Host '  Ayudante eliminado.' -ForegroundColor Green
  return
}

New-Item -ItemType Directory -Force -Path $dir | Out-Null
$codigo = @'
# Ayudante de WhatsApp del Generador SMS. Lo abre el enlace notariasms: de la aplicacion.
# Los datos llegan por el portapapeles; el enlace no admite parametros.
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms
Add-Type -Namespace Notaria -Name Ventana -MemberDefinition @"
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern System.IntPtr GetForegroundWindow();
[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(System.IntPtr h, out uint pid);
[System.Runtime.InteropServices.DllImport("user32.dll", CharSet=System.Runtime.InteropServices.CharSet.Unicode)] public static extern int GetWindowText(System.IntPtr h, System.Text.StringBuilder s, int n);
"@
$ESPERA = @{ Abrir = 25; Chat = 3000; ChatPrimeraVez = 9000; Archivo = 2500 }   # segundos / milisegundos
$registro = Join-Path $PSScriptRoot 'ultimo.log'
$temporal = Join-Path $env:TEMP 'AppSMSAyudanteWhatsApp'
Set-Content -LiteralPath $registro -Value ("{0:s} inicio" -f (Get-Date))

function Anotar($t) { Add-Content -LiteralPath $registro -Value ("{0:HH:mm:ss.fff} {1}" -f (Get-Date), $t) }
function Avisar($t) {
  Anotar "aviso: $t"
  $f = New-Object Windows.Forms.Form -Property @{ TopMost = $true }
  [void][Windows.Forms.MessageBox]::Show($f, $t, 'Generador SMS - WhatsApp', 'OK', 'Warning')
}
function VentanaActiva {
  $h = [Notaria.Ventana]::GetForegroundWindow()
  $idp = [uint32]0
  [void][Notaria.Ventana]::GetWindowThreadProcessId($h, [ref]$idp)
  $s = New-Object Text.StringBuilder 256
  [void][Notaria.Ventana]::GetWindowText($h, $s, 256)
  $p = Get-Process -Id $idp -ErrorAction SilentlyContinue
  @{ Proceso = "$($p.ProcessName)"; Titulo = $s.ToString() }
}
function EsWhatsApp {
  $v = VentanaActiva
  ($v.Proceso -like 'WhatsApp*') -or ($v.Proceso -in 'ApplicationFrameHost','msedgewebview2' -and $v.Titulo -like '*WhatsApp*')
}
function Portapapeles([scriptblock]$accion) {   # otro programa puede tenerlo ocupado un instante
  for ($i = 0; ; $i++) { try { return & $accion } catch { if ($i -ge 10) { throw }; Start-Sleep -Milliseconds 150 } }
}
function Pegar($que) {
  if (-not (EsWhatsApp)) { Anotar "activa: $((VentanaActiva).Proceso)"; throw 'WhatsApp ha dejado de estar en primer plano.' }
  [Windows.Forms.SendKeys]::SendWait('^v')
  Anotar "pegado: $que"
}

$unico = New-Object Threading.Mutex($false, 'AppSMSAyudanteWhatsApp')
if (-not $unico.WaitOne(0)) { exit }
$texto = ''
try {
  # 1. Leer y comprobar los datos
  $crudo = Portapapeles { [Windows.Forms.Clipboard]::GetText() }
  if (-not $crudo.StartsWith('{"notariasms":1,')) { Avisar 'No hay ninguna factura preparada. Pulse el boton desde el Generador SMS.'; exit }
  $d = $crudo | ConvertFrom-Json
  $texto = "$($d.texto)"
  if ("$($d.tel)" -notmatch '^[0-9]{8,15}$') { throw 'El telefono no es valido.' }

  # 2. Guardar los PDF en una carpeta temporal (se borran pasado un dia)
  if (Test-Path $temporal) { Get-ChildItem $temporal -Directory | Where-Object { $_.CreationTime -lt (Get-Date).AddDays(-1) } | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue }
  $carpeta = Join-Path $temporal ([guid]::NewGuid().ToString('N'))
  New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
  $lista = New-Object Collections.Specialized.StringCollection
  foreach ($p in @($d.pdf)) {
    $bytes = [Convert]::FromBase64String($p.datos)
    if ($bytes.Length -lt 5 -or [Text.Encoding]::ASCII.GetString($bytes, 0, 5) -ne '%PDF-') { throw 'El archivo no es un PDF.' }
    $nombre = ("$($p.nombre)" -replace '\.pdf$', '') -replace '[^\w \-()]', '_'
    if (-not $nombre.Trim()) { $nombre = 'factura' }
    if ($nombre.Length -gt 80) { $nombre = $nombre.Substring(0, 80) }
    $ruta = Join-Path $carpeta "$nombre.pdf"
    [IO.File]::WriteAllBytes($ruta, $bytes)
    [void]$lista.Add($ruta)
  }
  Anotar "archivos: $($lista.Count)"

  # 3. Abrir el chat y esperar a que WhatsApp este delante
  $yaAbierto = [bool](Get-Process -Name 'WhatsApp*' -ErrorAction SilentlyContinue)
  try { Start-Process "whatsapp://send?phone=$($d.tel)" } catch { throw 'No se encuentra WhatsApp para Windows en este equipo.' }
  $limite = (Get-Date).AddSeconds($ESPERA.Abrir)
  while (-not (EsWhatsApp)) {
    if ((Get-Date) -gt $limite) { Anotar "activa: $((VentanaActiva).Proceso)"; throw 'WhatsApp no se ha abierto a tiempo.' }
    Start-Sleep -Milliseconds 200
  }
  Anotar "whatsapp delante (ya abierto: $yaAbierto)"
  Start-Sleep -Milliseconds $(if ($yaAbierto) { $ESPERA.Chat } else { $ESPERA.ChatPrimeraVez })

  # 4. Pegar el PDF y, despues, el texto. No se pulsa Enviar.
  if ($lista.Count) {
    Portapapeles { [Windows.Forms.Clipboard]::SetFileDropList($lista) }
    Pegar 'pdf'
    Start-Sleep -Milliseconds $ESPERA.Archivo
  }
  Portapapeles { [Windows.Forms.Clipboard]::SetText($texto) }
  Pegar 'texto'
  Anotar 'fin'
} catch {
  $motivo = $_.Exception.Message
  if ($texto) { try { Portapapeles { [Windows.Forms.Clipboard]::SetText($texto) } } catch {} }
  Avisar "$motivo`n`nNo se ha enviado nada. El texto esta copiado: puede pegarlo con Ctrl+V y arrastrar el PDF al chat."
} finally { $unico.ReleaseMutex() }
'@
[IO.File]::WriteAllText($guion, $codigo, (New-Object Text.UTF8Encoding($true)))

New-Item -Path "$clave\shell\open\command" -Force | Out-Null
Set-ItemProperty -Path $clave -Name '(default)' -Value 'URL:Generador SMS - ayudante de WhatsApp'
Set-ItemProperty -Path $clave -Name 'URL Protocol' -Value ''
$ps = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
Set-ItemProperty -Path "$clave\shell\open\command" -Name '(default)' -Value "`"$ps`" -NoProfile -STA -ExecutionPolicy Bypass -WindowStyle Hidden -File `"$guion`""

Write-Host '  Ayudante instalado.' -ForegroundColor Green
Write-Host '  En el Generador SMS, cargue la factura, escriba el movil y pulse "Poner PDF y texto en el chat".'
Write-Host '  La primera vez, el navegador pedira permiso para abrirlo: marque "Permitir siempre".'
