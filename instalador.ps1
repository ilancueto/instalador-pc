# Instalador de drivers y programas para una PC con Windows 11.
#   -Modo Descargar : baja los instaladores oficiales a la carpeta "Instaladores" (hacelo en tu PC).
#   -Modo Instalar  : los instala uno atrás del otro (hacelo en la PC destino, como administrador).
# No incluye programas ni claves: todo se descarga del sitio oficial y cada licencia la carga su dueño.
param(
    [ValidateSet('Descargar', 'Instalar')]
    [string]$Modo = 'Descargar'
)

$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch { }

$Carpeta = Join-Path $PSScriptRoot 'Instaladores'
$Extra = Join-Path $Carpeta 'Extra'
New-Item -ItemType Directory -Force -Path $Extra | Out-Null

# Cuando salga una versión nueva, se cambia acá el nombre del archivo y la dirección.
$Programas = @(
    # Drivers para: MSI B550M-A PRO, Ryzen 7 5700 y GeForce RTX 5060, Windows 11. La red va primero.
    @{ Id = 'red'; Nombre = 'Driver de red por cable (Realtek, de MSI)'
       Archivo = 'realtek_pcielan_w11.zip'
       Url = 'https://download.msi.com/dvr_exe/mb/realtek_pcielan_w11.zip'
       Sha256 = 'a524b0677e98fb075afce2623e2e51c74f34c699dcb537029bc6ceef56921995'
       Pagina = 'https://www.msi.com/Motherboard/B550M-A-PRO/support'
       Ejecutar = 'setup.exe'
       Aviso = '' }
    @{ Id = 'chipset'; Nombre = 'Driver del chipset AMD (de MSI)'
       Archivo = 'amd_chipset_drivers_am4_am5.zip'
       Url = 'https://download.msi.com/dvr_exe/mb/amd_chipset_drivers_am4_am5.zip'
       Sha256 = 'cad9729c190a235be857b117814c178ffe3cb8a3fa72c9422b858ff897c1254c'
       Pagina = 'https://www.msi.com/Motherboard/B550M-A-PRO/support'
       Aviso = 'Si pide reiniciar, elegí "más tarde".' }
    @{ Id = 'audio'; Nombre = 'Driver de audio (Realtek, de MSI)'
       Archivo = 'realtek_audio_R.zip'
       Url = 'https://download.msi.com/dvr_exe/mb/realtek_audio_R.zip'
       Sha256 = '4ede1406f08e29394a202fcbdfd960e018caee6073dd9b8d2839aec0771f0b13'
       Pagina = 'https://www.msi.com/Motherboard/B550M-A-PRO/support'
       Ejecutar = 'setup.exe'
       Aviso = 'Si pide reiniciar, elegí "más tarde".' }
    @{ Id = 'video'; Nombre = 'Driver de video NVIDIA GeForce 621.47 (RTX 5060)'
       Archivo = '621.47-desktop-win10-win11-64bit-international-dch-whql.exe'
       Url = 'https://us.download.nvidia.com/Windows/621.47/621.47-desktop-win10-win11-64bit-international-dch-whql.exe'
       Pagina = 'https://www.nvidia.com/download/driverResults.aspx/288950/en-us/1000/'
       Aviso = 'Es grande y tarda. Si pide reiniciar, elegí "más tarde".' }
    @{ Id = 'wacom'; Nombre = 'Driver de la tableta de firma Wacom STU-540'
       Archivo = 'Wacom-STU-Driver-5.4.5.exe'
       Url = 'https://cdn.wacom.com/u/marketplace/INK-SDK/faqs/stu/Wacom-STU-Driver-5.4.5.exe'
       Pagina = 'https://developer-support.wacom.com/hc/en-us/articles/9354527258007-STU-Driver-Installation'
       Aviso = '' }
    @{ Id = 'token'; Nombre = 'Driver del token de firma digital (mToken CryptoIDE)'
       Archivo = 'MSCryptoIDE_Spanish_v2.1.3.306.zip'
       Url = 'https://dpc.neuquen.gov.ar/softwareITC/driver_token/MSCryptoIDE_Spanish_v2.1.3.306.zip'
       Pagina = 'https://dpc.neuquen.gov.ar/PreguntaFrecuente/Detalle/324'
       Aviso = 'No conectes el token hasta que termine esta instalación.' }
    @{ Id = 'certificados'; Nombre = 'Certificados de firma digital de Argentina'
       Archivo = 'Certificados_AC.zip'
       Url = 'https://pki.jgm.gov.ar/docs/Certificados_AC.zip'
       Pagina = 'https://www.argentina.gob.ar/jefatura/innovacion-ciencia-y-tecnologia/innovacion/firma-digital/ac-onti/descargas-y-tutoriales'
       Aviso = '' }
    @{ Id = 'adobe'; Nombre = 'Adobe Creative Cloud (desde ahí: Photoshop y Acrobat Pro)'
       Archivo = 'ACCCx6_11_1_1_9.zip'
       Url = 'https://ccmdls.adobe.com/AdobeProducts/StandaloneBuilds/ACCC/ESD/6.11.1/1.9/win64/ACCCx6_11_1_1_9.zip'
       Pagina = 'https://helpx.adobe.com/download-install/apps/download-install-apps/creative-cloud-apps/download-creative-cloud-desktop-app-using-direct-links.html'
       Ejecutar = 'Set-up.exe'
       Aviso = 'Al terminar, iniciá sesión con la cuenta de Adobe que tiene la licencia e instalá Photoshop (2026) y Acrobat Pro.' }
    @{ Id = 'camtasia'; Nombre = 'Camtasia'
       Archivo = 'camtasia.exe'
       Url = 'https://download.techsmith.com/camtasiastudio/releases/camtasia.exe'
       Pagina = 'https://www.techsmith.com/download/camtasia/'
       Aviso = 'Baja la última versión. Si la clave es de una versión anterior, bajá esa desde TechSmith y ponela en Instaladores\Extra (y saltá este paso).' }
    @{ Id = 'anydesk'; Nombre = 'AnyDesk'
       Archivo = 'AnyDesk.exe'
       Url = 'https://download.anydesk.com/AnyDesk.exe'
       Pagina = 'https://anydesk.com/en/downloads/windows'
       Aviso = 'Se abre sin instalar: usá la opción "Instalar AnyDesk" dentro del programa.' }
    @{ Id = 'egraphing'; Nombre = 'E-Graphing PLUS'
       Archivo = 'e-Graphing-PLUS_3.10.18.7_x64.msi'
       Url = 'https://e-graphing-plus.com.ar/public/e-Graphing%20PLUS_3.10.18.7_x64.msi'
       Pagina = 'https://e-graphing-plus.com.ar/manuales-instructivos/'
       Aviso = 'Conectá la llave física del E-Graphing antes de seguir.' }
    @{ Id = 'nega'; Nombre = 'NEGA 6 v5.5.0'
       Archivo = 'NEGA-6-v5.5.0'; SinExtension = $true
       Url = 'https://1drv.ms/u/c/78b2f431e64455a3/IQDLIgP0pdGBSqf2-fgy1Z4QAUiNji9PKFP43pMB7gaQ0Zs?download=1'
       Pagina = 'https://www.macwinlincps.com/en/download-nega-macwinlin-cps/'
       Aviso = 'Al abrirlo pide la clave de validación de MacWinLin, una por computadora.' }
    @{ Id = 'imagej'; Nombre = 'ImageJ 1.54 (64 bits, con Java incluido)'
       Archivo = 'ij154-win-java8.zip'
       Url = 'https://wsr.imagej.net/distros/win/ij154-win-java8.zip'
       Pagina = 'https://imagej.net/ij/download.html'
       Aviso = 'Queda en C:\ImageJ con un acceso directo en el escritorio.' }
)

$PaginaEpson = 'https://epson.com.ar/Soporte/sl/s'
$PaginaAcrobat = 'https://www.adobe.com/download/acrobat'

# Mira los primeros bytes para saber qué es: programa, instalador o zip. Una página de error no es nada de eso.
function Get-TipoArchivo([string]$Ruta) {
    if (-not (Test-Path -LiteralPath $Ruta -PathType Leaf)) { return '' }
    $flujo = [IO.File]::OpenRead($Ruta)
    try {
        $b = New-Object byte[] 2
        if ($flujo.Read($b, 0, 2) -lt 2) { return '' }
    } finally { $flujo.Close() }
    switch ('{0:X2}{1:X2}' -f $b[0], $b[1]) {
        '4D5A' { return '.exe' }
        'D0CF' { return '.msi' }
        '504B' { return '.zip' }
        default { return '' }
    }
}

function Test-Archivo([string]$Ruta) {
    $nombre = $Ruta -replace '\.parcial$', ''
    $tipo = Get-TipoArchivo $Ruta
    return ($tipo -ne '') -and ($tipo -eq [IO.Path]::GetExtension($nombre).ToLower())
}

function Get-Programa($p) {
    # Cuando el enlace no dice el nombre del archivo, la extensión sale del contenido.
    if ($p.SinExtension) {
        $ya = @('.exe', '.msi', '.zip' | ForEach-Object { "$($p.Archivo)$_" } | Where-Object { Test-Archivo (Join-Path $Carpeta $_) })
        if ($ya.Count -gt 0) {
            $p.Archivo = $ya[0]; $p.SinExtension = $false
        }
    }
    $destino = Join-Path $Carpeta $p.Archivo
    if (Test-Archivo $destino) {
        Write-Host "  Ya estaba descargado: $($p.Archivo)" -ForegroundColor DarkGray
        return $true
    }
    $parcial = "$destino.parcial"
    Write-Host "  Descargando $($p.Archivo) ..."
    & curl.exe --location --fail --retry 2 --connect-timeout 30 --progress-bar --output $parcial $p.Url
    $bajo = $LASTEXITCODE -eq 0
    if ($bajo -and $p.SinExtension) {
        $sirve = (Get-TipoArchivo $parcial) -ne ''
        if ($sirve) {
            $p.Archivo = "$($p.Archivo)$(Get-TipoArchivo $parcial)"
            $p.SinExtension = $false
            $destino = Join-Path $Carpeta $p.Archivo
        }
    } else {
        $sirve = $bajo -and (Test-Archivo $parcial)
    }
    # La huella publicada por el fabricante confirma que el archivo es el mismo que anuncia su página.
    if ($sirve -and $p.Sha256 -and (Get-FileHash -LiteralPath $parcial -Algorithm SHA256).Hash -ne $p.Sha256) {
        Write-Host '  Ojo: la huella del archivo no coincide. Puede ser una versión nueva o una descarga dañada.' -ForegroundColor Yellow
        Write-Host "  Compará en: $($p.Pagina)" -ForegroundColor Yellow
        $sirve = (Read-Host '  Usarlo igual? (s/n)') -eq 's'
    }
    if ($sirve) {
        Move-Item -LiteralPath $parcial -Destination $destino -Force
        return $true
    }
    Remove-Item -LiteralPath $parcial -Force -ErrorAction SilentlyContinue
    Write-Host "  No se pudo bajar. Bajalo a mano de: $($p.Pagina)" -ForegroundColor Yellow
    Write-Host "  y guardalo en: $Extra" -ForegroundColor Yellow
    return $false
}

# Si Windows no puede verificar quién firmó el instalador, se pregunta antes de abrirlo.
function Start-Instalador([string]$Ruta) {
    if (Get-Command Get-AuthenticodeSignature -ErrorAction SilentlyContinue) {
        $firma = Get-AuthenticodeSignature -LiteralPath $Ruta
        if ($firma.Status -ne 'Valid') {
            Write-Host "  Ojo: Windows no pudo verificar la firma digital de $(Split-Path $Ruta -Leaf)." -ForegroundColor Yellow
            if ((Read-Host '  Abrirlo igual? (s/n)') -ne 's') { throw 'No se abrió: la firma no se pudo verificar.' }
        }
    }
    if ([IO.Path]::GetExtension($Ruta).ToLower() -eq '.msi') {
        Start-Process -FilePath 'msiexec.exe' -ArgumentList "/i `"$Ruta`""
    } else {
        Start-Process -FilePath $Ruta -WorkingDirectory (Split-Path $Ruta -Parent)
    }
    Read-Host '  Terminá la instalación en la ventana que se abrió y apretá Enter para seguir' | Out-Null
}

function Expand-ZipTemporal([string]$Ruta) {
    $destino = Join-Path ([IO.Path]::GetTempPath()) ('instalador-' + [IO.Path]::GetFileNameWithoutExtension($Ruta))
    if (Test-Path -LiteralPath $destino) { Remove-Item -LiteralPath $destino -Recurse -Force }
    Expand-Archive -LiteralPath $Ruta -DestinationPath $destino -Force
    return $destino
}

function Install-ImageJ([string]$Zip) {
    $temp = Expand-ZipTemporal $Zip
    $exe = Get-ChildItem -LiteralPath $temp -Recurse -Filter 'ImageJ.exe' | Select-Object -First 1
    if (-not $exe) { throw 'El zip de ImageJ no trae ImageJ.exe' }
    $destino = 'C:\ImageJ'
    New-Item -ItemType Directory -Force -Path $destino | Out-Null
    Copy-Item -Path (Join-Path $exe.DirectoryName '*') -Destination $destino -Recurse -Force
    $escritorio = [Environment]::GetFolderPath('CommonDesktopDirectory')
    $acceso = (New-Object -ComObject WScript.Shell).CreateShortcut((Join-Path $escritorio 'ImageJ.lnk'))
    $acceso.TargetPath = Join-Path $destino 'ImageJ.exe'
    $acceso.WorkingDirectory = $destino
    $acceso.Save()
    Write-Host "  ImageJ quedó en $destino" -ForegroundColor Green
}

function Install-Programa($p) {
    $ruta = Join-Path $Carpeta $p.Archivo
    if ($p.Id -eq 'imagej') { Install-ImageJ $ruta; return }
    if ([IO.Path]::GetExtension($ruta).ToLower() -ne '.zip') { Start-Instalador $ruta; return }

    $temp = Expand-ZipTemporal $ruta
    $todos = @(Get-ChildItem -LiteralPath $temp -Recurse -File | Where-Object { $_.Extension -in '.exe', '.msi' })
    if ($p.Ejecutar) {
        # Si hay varios con ese nombre, vale el que está más arriba en el zip.
        $elegido = @($todos | Where-Object { $_.Name -eq $p.Ejecutar } | Sort-Object { $_.FullName.Length } | Select-Object -First 1)
        if ($elegido.Count -eq 1) { $todos = $elegido }
    }
    if ($todos.Count -eq 1) {
        Start-Instalador $todos[0].FullName
    } else {
        Write-Host '  Se abre la carpeta: ejecutá a mano el instalador que corresponda.' -ForegroundColor Yellow
        Start-Process -FilePath 'explorer.exe' -ArgumentList "`"$temp`""
        Read-Host '  Apretá Enter cuando termines' | Out-Null
    }
}

function Show-Resumen($lista) {
    Write-Host ''
    Write-Host '===== Resumen =====' -ForegroundColor Cyan
    foreach ($linea in $lista) { Write-Host "  $linea" }
}

$resumen = @()

if ($Modo -eq 'Descargar') {
    Write-Host 'Descargando los instaladores oficiales (son varios GB en total, con buena conexión).' -ForegroundColor Cyan
    foreach ($p in $Programas) {
        Write-Host ''
        Write-Host $p.Nombre -ForegroundColor Cyan
        if (Get-Programa $p) { $resumen += "OK     $($p.Nombre)" } else { $resumen += "FALTA  $($p.Nombre)" }
    }
    # Copia descomprimida del driver de red, por si el asistente de Windows lo pide antes de tener internet.
    $zipRed = Join-Path $Carpeta 'realtek_pcielan_w11.zip'
    if (Test-Archivo $zipRed) {
        try { Expand-Archive -LiteralPath $zipRed -DestinationPath (Join-Path $Carpeta 'Drivers-red') -Force }
        catch { Write-Host "  No se pudo descomprimir el driver de red: $($_.Exception.Message)" -ForegroundColor Yellow }
    }
    Show-Resumen $resumen
    Write-Host ''
    Write-Host 'Queda para bajar a mano el driver del escáner Epson (buscá el modelo):' -ForegroundColor Cyan
    Write-Host "  $PaginaEpson"
    Write-Host "  Guardalo, junto con lo que diga FALTA arriba, en: $Extra"
    if ((Read-Host 'Abrir la página de Epson ahora? (s/n)') -eq 's') {
        Start-Process $PaginaEpson
    }
    return
}

# ----- Modo Instalar -----
Write-Host 'Se instala de a un programa. En cada paso: Enter para instalar, S para saltarlo.' -ForegroundColor Cyan
foreach ($p in $Programas) {
    Write-Host ''
    Write-Host $p.Nombre -ForegroundColor Cyan
    if ($p.Aviso) { Write-Host "  $($p.Aviso)" }
    if ((Read-Host '  Enter = instalar, S = saltar') -eq 's') { $resumen += "SALTADO  $($p.Nombre)"; continue }
    try {
        if (-not (Get-Programa $p)) { $resumen += "FALTA    $($p.Nombre)"; continue }
        Install-Programa $p
        $resumen += "HECHO    $($p.Nombre)"
    } catch {
        Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
        $resumen += "ERROR    $($p.Nombre)"
    }
}

# Lo que se bajó a mano: NEGA, escáner Epson, versiones anteriores, etc.
$manuales = @(Get-ChildItem -LiteralPath $Extra -File | Where-Object { $_.Extension -in '.exe', '.msi', '.zip' })
foreach ($archivo in $manuales) {
    Write-Host ''
    Write-Host "Extra: $($archivo.Name)" -ForegroundColor Cyan
    if ((Read-Host '  Enter = instalar, S = saltar') -eq 's') { $resumen += "SALTADO  $($archivo.Name)"; continue }
    try {
        if ($archivo.Extension -eq '.zip') {
            Install-Programa @{ Id = 'extra'; Archivo = (Join-Path 'Extra' $archivo.Name) }
        } else {
            Start-Instalador $archivo.FullName
        }
        $resumen += "HECHO    $($archivo.Name)"
    } catch {
        Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
        $resumen += "ERROR    $($archivo.Name)"
    }
}

# Prezi se usa desde el navegador: se deja un acceso directo.
$escritorio = [Environment]::GetFolderPath('CommonDesktopDirectory')
if ($escritorio) {
    Set-Content -LiteralPath (Join-Path $escritorio 'Prezi.url') -Value "[InternetShortcut]`r`nURL=https://prezi.com/"
    $resumen += 'HECHO    Prezi (acceso directo en el escritorio)'
}

Show-Resumen $resumen
Write-Host ''
Write-Host 'Reiniciá la PC al terminar para que tomen los drivers.' -ForegroundColor Cyan
Write-Host 'Pendiente a mano:' -ForegroundColor Cyan
Write-Host "  - Escáner Epson, si no estaba en Extra: $PaginaEpson"
Write-Host "  - Acrobat, si la licencia no es de Creative Cloud: $PaginaAcrobat"
Write-Host '  - Copia de seguridad de Windows ya viene con Windows: se configura a continuación.'
if ((Read-Host 'Abrir la configuración de Copia de seguridad de Windows? (s/n)') -eq 's') {
    Start-Process 'ms-settings:backup'
}
