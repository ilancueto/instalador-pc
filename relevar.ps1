# Se corre en la PC destino ANTES de formatear, como administrador.
#   1) Guarda un informe de los componentes (sin números de serie, MAC, usuario ni nombre del equipo).
#   2) Respalda los drivers de terceros que tiene instalados.
# Todo queda en la carpeta "Relevamiento", al lado de este archivo.

$ErrorActionPreference = 'Stop'

$Destino = Join-Path $PSScriptRoot ('Relevamiento\' + (Get-Date -Format 'yyyyMMdd-HHmmss'))
$Drivers = Join-Path $Destino 'drivers'
New-Item -ItemType Directory -Force -Path $Drivers | Out-Null
$Informe = Join-Path $Destino 'informe-pc.txt'

$lineas = New-Object System.Collections.Generic.List[string]

# El identificador de hardware termina antes de la tercera barra: lo que sigue puede ser un número de serie.
function Get-IdHardware([string]$Id) {
    if (-not $Id) { return '' }
    $partes = $Id.Split('\')
    if ($partes.Count -ge 2) { return $partes[0] + '\' + $partes[1] }
    return $partes[0]
}

# Las impresoras en red suelen llamarse EPSON + parte de la MAC, o llevarla entre corchetes.
function Get-NombreLimpio([string]$Nombre) {
    if (-not $Nombre) { return '' }
    $limpio = $Nombre -replace '(?i)\bEPSON[0-9A-F]{6}\b', 'EPSON'
    $limpio = $limpio -replace '\s*\[[0-9A-Fa-f:\-]{6,}\]', ''
    $limpio = $limpio -replace '\\\\[^\\\s]+\\', ''
    return $limpio.Trim()
}

function Add-Seccion([string]$Titulo, [scriptblock]$Consulta) {
    $lineas.Add('')
    $lineas.Add("== $Titulo ==")
    try {
        $resultado = @(& $Consulta)
        if ($resultado.Count -eq 0) { $lineas.Add('(no se detectó nada)') }
        foreach ($r in $resultado) { $lineas.Add([string]$r) }
    } catch {
        $lineas.Add("(no se pudo leer: $($_.Exception.Message))")
    }
}

Write-Host 'Leyendo los componentes...' -ForegroundColor Cyan
$lineas.Add("Informe de la PC - $(Get-Date -Format 'yyyy-MM-dd HH:mm')")

Add-Seccion 'Windows' {
    Get-CimInstance Win32_OperatingSystem | ForEach-Object { "$($_.Caption) | versión $($_.Version) | $($_.OSArchitecture)" }
}
Add-Seccion 'Equipo' {
    Get-CimInstance Win32_ComputerSystem | ForEach-Object {
        "Fabricante: $($_.Manufacturer) | Modelo: $($_.Model) | RAM: $([math]::Round($_.TotalPhysicalMemory / 1GB)) GB"
    }
}
Add-Seccion 'Placa madre y BIOS' {
    Get-CimInstance Win32_BaseBoard | ForEach-Object { "Placa: $($_.Manufacturer) $($_.Product)" }
    Get-CimInstance Win32_BIOS | ForEach-Object { "BIOS: $($_.Manufacturer) $($_.SMBIOSBIOSVersion)" }
}
Add-Seccion 'Procesador' {
    Get-CimInstance Win32_Processor | ForEach-Object { $_.Name.Trim() }
}
Add-Seccion 'Video' {
    Get-CimInstance Win32_VideoController | ForEach-Object {
        "$($_.Name) | driver $($_.DriverVersion) | $(Get-IdHardware $_.PNPDeviceID)"
    }
}
Add-Seccion 'Red (cable y Wi-Fi)' {
    Get-CimInstance Win32_NetworkAdapter | Where-Object { $_.PhysicalAdapter } | ForEach-Object {
        "$($_.Name) | $(Get-IdHardware $_.PNPDeviceID)"
    }
}
Add-Seccion 'Audio' {
    Get-CimInstance Win32_SoundDevice | ForEach-Object { "$($_.Name) | $(Get-IdHardware $_.PNPDeviceID)" }
}
Add-Seccion 'Impresoras, escáneres y tableta de firma' {
    Get-CimInstance Win32_PnPEntity |
        Where-Object { $_.PNPClass -in 'Image', 'Printer', 'PrintQueue' -or $_.PNPDeviceID -like '*VID_056A*' } |
        ForEach-Object {
            $id = Get-IdHardware $_.PNPDeviceID
            if ($id -like 'SWD\*') { Get-NombreLimpio $_.Name } else { "$(Get-NombreLimpio $_.Name) | $id" }
        } | Sort-Object -Unique
}
Add-Seccion 'Dispositivos con problemas o sin driver' {
    Get-CimInstance Win32_PnPEntity | Where-Object { $_.ConfigManagerErrorCode -ne 0 } | ForEach-Object {
        "$(Get-NombreLimpio $_.Name) | código $($_.ConfigManagerErrorCode) | $(Get-IdHardware $_.PNPDeviceID)"
    }
}

Set-Content -LiteralPath $Informe -Value $lineas -Encoding UTF8
Write-Host "Informe guardado en: $Informe" -ForegroundColor Green

Write-Host ''
Write-Host 'Respaldando los drivers instalados (puede tardar varios minutos)...' -ForegroundColor Cyan
& pnputil.exe /export-driver * $Drivers | Out-Null
$codigo = $LASTEXITCODE
$cantidad = @(Get-ChildItem -LiteralPath $Drivers -Recurse -Filter '*.inf').Count
if ($codigo -eq 0 -and $cantidad -gt 0) {
    Write-Host "Respaldo listo: $cantidad paquetes de drivers." -ForegroundColor Green
} else {
    Write-Host "OJO: el respaldo no terminó bien (código $codigo, $cantidad paquetes). No formatees todavía." -ForegroundColor Yellow
    Write-Host 'Revisá que haya lugar libre en el pendrive y volvé a correr 0-RELEVAR.bat.' -ForegroundColor Yellow
}
Write-Host ''
Write-Host 'Mandá el archivo informe-pc.txt para buscar los drivers oficiales.'
