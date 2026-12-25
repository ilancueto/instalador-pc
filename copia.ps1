# Copia de seguridad de los archivos personales.
# Solo copia: no borra ni mueve nada del origen, y cada vez crea una carpeta nueva con la fecha.
# Se puede usar todas las veces que haga falta. No necesita permisos de administrador.

$ErrorActionPreference = 'Stop'

function Format-GB($bytes) { '{0:N1} GB' -f ($bytes / 1GB) }

# Recorre una carpeta sin entrar en accesos directos de sistema, que pueden dar vueltas sin fin.
function Get-Archivos([string]$Ruta) {
    $pila = New-Object System.Collections.Stack
    $pila.Push($Ruta)
    while ($pila.Count -gt 0) {
        foreach ($item in @(Get-ChildItem -LiteralPath $pila.Pop() -Force -ErrorAction SilentlyContinue)) {
            if (-not $item.PSIsContainer) { $item }
            elseif ($item.LinkType -ne 'Junction' -and $item.LinkType -ne 'SymbolicLink') { $pila.Push($item.FullName) }
        }
    }
}

# ----- Qué copiar -----
$descargas = $null
try {
    $claves = Get-ItemProperty 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\User Shell Folders'
    $descargas = [Environment]::ExpandEnvironmentVariables($claves.'{374DE290-123F-4565-9164-39C4925E467B}')
} catch { }
if (-not $descargas) { $descargas = Join-Path $env:USERPROFILE 'Downloads' }

$candidatas = @(
    @{ Nombre = 'Escritorio'; Ruta = [Environment]::GetFolderPath('Desktop') }
    @{ Nombre = 'Documentos'; Ruta = [Environment]::GetFolderPath('MyDocuments') }
    @{ Nombre = 'Imágenes';   Ruta = [Environment]::GetFolderPath('MyPictures') }
    @{ Nombre = 'Descargas';  Ruta = $descargas }
    @{ Nombre = 'Videos';     Ruta = [Environment]::GetFolderPath('MyVideos') }
    @{ Nombre = 'Música';     Ruta = [Environment]::GetFolderPath('MyMusic') }
)
$candidatas = @($candidatas | Where-Object { $_.Ruta -and (Test-Path -LiteralPath $_.Ruta) })

Write-Host 'COPIA DE SEGURIDAD' -ForegroundColor Cyan
Write-Host ''
for ($i = 0; $i -lt $candidatas.Count; $i++) {
    Write-Host "  $($i + 1)) $($candidatas[$i].Nombre)  ($($candidatas[$i].Ruta))"
}
$respuesta = Read-Host 'Qué copiar? Enter = todo, o los números separados por coma (ej: 1,2,3)'
if ($respuesta.Trim()) {
    $numeros = @($respuesta -split '[,; ]+' | Where-Object { $_ -match '^\d+$' } | ForEach-Object { [int]$_ })
    $elegidas = @(for ($i = 0; $i -lt $candidatas.Count; $i++) { if ($numeros -contains ($i + 1)) { $candidatas[$i] } })
} else {
    $elegidas = $candidatas
}

$extra = 0
while ($true) {
    $ruta = (Read-Host 'Sumar otra carpeta? Pegá la ruta, o Enter para seguir').Trim().Trim('"')
    if (-not $ruta) { break }
    if (-not (Test-Path -LiteralPath $ruta -PathType Container)) {
        Write-Host '  No encuentro esa carpeta.' -ForegroundColor Yellow
        continue
    }
    $extra++
    $hoja = (Split-Path $ruta.TrimEnd('\') -Leaf) -replace '[\\/:*?"<>|]', ''
    $elegidas += @{ Nombre = "Otra $extra - $hoja"; Ruta = (Get-Item -LiteralPath $ruta).FullName }
}
if ($elegidas.Count -eq 0) { Write-Host 'No elegiste ninguna carpeta. No se copió nada.'; return }

Write-Host ''
Write-Host 'Calculando cuánto ocupa...'
$archivos = @(foreach ($c in $elegidas) { Get-Archivos $c.Ruta })
$total = [long]($archivos | Measure-Object -Property Length -Sum).Sum
Write-Host "  $($archivos.Count) archivos, $(Format-GB $total)"

# ----- Dónde guardar -----
while ($true) {
    $discos = @(Get-CimInstance Win32_LogicalDisk | Where-Object { $_.DriveType -in 2, 3 })
    Write-Host ''
    for ($i = 0; $i -lt $discos.Count; $i++) {
        $d = $discos[$i]
        Write-Host "  $($i + 1)) $($d.DeviceID) $($d.VolumeName)  libre: $(Format-GB $d.FreeSpace)  ($($d.FileSystem))"
    }
    $respuesta = (Read-Host 'En qué disco guardar la copia? Número, o X para cancelar (podés enchufar otro y apretar Enter)').Trim()
    if ($respuesta -eq 'x') { Write-Host 'Cancelado. No se copió nada.'; return }
    if ($respuesta -notmatch '^\d+$' -or [int]$respuesta -lt 1 -or [int]$respuesta -gt $discos.Count) { continue }
    $disco = $discos[[int]$respuesta - 1]

    if ($disco.FreeSpace -lt $total) {
        Write-Host "  NO HAY ESPACIO: faltan $(Format-GB ($total - $disco.FreeSpace)). Elegí otro disco o cancelá." -ForegroundColor Red
        continue
    }
    if ($disco.DeviceID -eq $env:SystemDrive) {
        Write-Host '  Ojo: es el mismo disco de Windows. Si se rompe o se formatea, perdés la copia.' -ForegroundColor Yellow
        if ((Read-Host '  Usarlo igual? (s/n)') -ne 's') { continue }
    }
    if ($disco.FileSystem -eq 'FAT32') {
        $grandes = @($archivos | Where-Object { $_.Length -ge 4GB })
        if ($grandes.Count -gt 0) {
            Write-Host "  Ojo: este disco es FAT32 y no admite archivos de 4 GB o más. Estos $($grandes.Count) NO se van a copiar:" -ForegroundColor Yellow
            $grandes | Select-Object -First 10 | ForEach-Object { Write-Host "    $($_.FullName)" }
            if ((Read-Host '  Seguir igual? (s/n)') -ne 's') { continue }
        }
    }

    $destino = Join-Path ($disco.DeviceID + '\') (Join-Path 'Copias de seguridad' ('Copia ' + (Get-Date -Format 'yyyy-MM-dd HH-mm-ss')))
    # Si el destino queda adentro de una carpeta que se copia, la copia se copiaría a sí misma.
    $adentro = @($elegidas | Where-Object { $destino.StartsWith($_.Ruta.TrimEnd('\') + '\', [StringComparison]::OrdinalIgnoreCase) })
    if ($adentro.Count -gt 0) {
        Write-Host '  Ese disco está adentro de lo que querés copiar. Elegí otro.' -ForegroundColor Yellow
        continue
    }
    break
}

# ----- Copiar -----
New-Item -ItemType Directory -Force -Path $destino | Out-Null
$registro = Join-Path $destino 'registro.txt'
$fallas = @()

foreach ($c in $elegidas) {
    $origen = $c.Ruta.TrimEnd('\')
    if ($origen.EndsWith(':')) { $origen = "$origen\." }
    $donde = Join-Path $destino $c.Nombre
    Write-Host ''
    Write-Host "Copiando $($c.Nombre)..." -ForegroundColor Cyan
    # /E copia con subcarpetas. A propósito no hay /MIR, /PURGE ni /MOVE: esos borran.
    & robocopy.exe $origen $donde /E /XJ /FFT /R:1 /W:1 /COPY:DAT /DCOPY:DAT /NFL /NDL /NP "/UNILOG+:$registro"
    $codigo = $LASTEXITCODE

    # Segunda pasada que solo lista (/L): lo que todavía copiaría es lo que no llegó.
    $lista = Join-Path $destino 'pendientes.tmp'
    & robocopy.exe $origen $donde /E /XJ /XX /FFT /R:0 /W:0 /L /NJH /NJS /NDL /NC /NS /NP /FP "/UNILOG:$lista" | Out-Null
    $pendientes = @()
    if (Test-Path -LiteralPath $lista) {
        $pendientes = @(Get-Content -LiteralPath $lista | ForEach-Object { $_.Trim() } | Where-Object { $_ })
        Remove-Item -LiteralPath $lista -Force
    }
    # Robocopy devuelve 8 o más cuando algo falló.
    if ($codigo -ge 8 -and $pendientes.Count -eq 0) { $pendientes = @("$($c.Nombre): hubo errores, revisá registro.txt") }
    $fallas += $pendientes

    # Al copiar la raíz de un disco, Windows puede dejar la carpeta como oculta.
    if ($origen.EndsWith('\.') -and (Test-Path -LiteralPath $donde)) { & attrib.exe -h -s $donde }
}

# ----- Resumen -----
Write-Host ''
Write-Host '===== Resumen =====' -ForegroundColor Cyan
Write-Host "  Copia guardada en: $destino"
if ($fallas.Count -eq 0) {
    Write-Host '  Se copió todo lo que se pudo leer: no quedó nada pendiente.' -ForegroundColor Green
} else {
    $informe = Join-Path $destino 'NO-COPIADOS.txt'
    Set-Content -LiteralPath $informe -Value $fallas -Encoding UTF8
    Write-Host "  OJO: hay $($fallas.Count) cosas que NO se copiaron:" -ForegroundColor Red
    $fallas | Select-Object -First 15 | ForEach-Object { Write-Host "    $_" }
    Write-Host "  La lista completa está en: $informe"
    Write-Host '  Cerrá los programas abiertos y volvé a hacer la copia antes de formatear.' -ForegroundColor Yellow
}
Write-Host '  Abrí un par de archivos de la copia para confirmar que se ven bien.'
