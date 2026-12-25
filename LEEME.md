# Instalador de drivers y programas (Windows 11)

Baja cada cosa de su sitio oficial y la instala en orden: primero los drivers, después los programas. No trae programas, cracks ni claves.

## Pasos

1. **En tu PC:** descomprimí el zip y hacé doble clic en `1-DESCARGAR.bat`.
2. **Mirá el resumen.** Lo que diga FALTA se baja a mano desde la página que muestra. Guardalo en `Instaladores\Extra`, junto con el driver del escáner Epson cuando sepas el modelo.
3. **Creá el pendrive booteable de Windows.** Esto va primero porque borra todo el pendrive.
4. **Copiá esta carpeta entera al pendrive.** Conviene uno de 32 GB.
5. **En la PC destino, antes de formatear:** con Windows abierto y el escáner y la tableta conectados y prendidos, doble clic en `0-RELEVAR.bat`. Guarda en `Relevamiento` el informe `informe-pc.txt` y los drivers instalados.
6. **Mandá `informe-pc.txt`** para buscar los drivers oficiales de cada fabricante.
7. **Formateá** (leé antes la sección de abajo).
8. **Después de formatear:** `3-RESTAURAR-DRIVERS.bat` repone los drivers respaldados.
9. **Instalá drivers y programas:** `2-INSTALAR.bat`. Seguí cada ventana y volvé al script con Enter. Si la PC se reinicia en el medio, volvé a abrirlo y saltá con S lo que ya está.

Si la PC es nueva y todavía no tiene Windows, no hay nada para relevar ni respaldar: saltá los pasos 5 a 8.

Si Windows muestra "Windows protegió su PC", es porque el `.bat` vino de internet: "Más información" y "Ejecutar de todas formas".

El respaldo guarda drivers, no programas ni archivos. Las aplicaciones del escáner o la impresora se bajan aparte. El informe no lleva números de serie, direcciones MAC, usuario ni nombre del equipo.

## Drivers incluidos

Para una PC con motherboard **MSI B550M-A PRO**, **Ryzen 7 5700** y **GeForce RTX 5060**. En otra PC, saltalos.

| Driver | Versión | De dónde |
|---|---|---|
| Red por cable Realtek | 10.79.50.1003 | MSI |
| Chipset AMD | 8.03.25.247 | MSI |
| Audio Realtek | 6.0.10007.1 | MSI |
| Video GeForce | 621.47 | NVIDIA |

El SSD NVMe y las memorias usan lo que ya trae Windows. La fuente y el gabinete no llevan driver.

Si al instalar Windows pide internet y no hay red, tocá "Instalar controlador" y elegí la carpeta `Instaladores\Drivers-red`.

## Tené a mano

| Programa | Qué necesita |
|---|---|
| Photoshop y Acrobat Pro | Cuenta de Adobe con la licencia |
| Camtasia | Clave. Sirve para una versión en particular; el script baja la última |
| NEGA | Clave de validación de MacWinLin, una por computadora. El script baja la 6 v5.5.0 |
| E-Graphing PLUS | Llave física conectada antes de instalar |
| Firma digital | El token y su PIN (no lo anotes acá) |
| AnyDesk | Gratis para uso personal; el uso profesional pide licencia |
| Prezi | Se usa en el navegador con su cuenta |
| Copia de seguridad de Windows | Ya viene con Windows |

## Copia de seguridad (cuando quieras)

Doble clic en `COPIA-DE-SEGURIDAD.bat` en la PC de la que querés copiar, con el usuario de siempre.

- Ofrece Escritorio, Documentos, Imágenes, Descargas, Videos y Música, y podés sumar otras carpetas.
- Elegís el disco. Cada vez crea `Copias de seguridad\Copia <fecha y hora>`, sin borrar nada del origen ni las copias viejas.
- Si no hay lugar, avisa antes de copiar. Al final lista lo que no se pudo copiar.
- **Mejor un disco externo.** El pendrive booteable es FAT32: tiene poco lugar y no admite archivos de 4 GB o más.
- No copia programas, claves, favoritos del navegador ni el certificado del token.
- Para recuperar algo, abrí la carpeta de la copia y copiá los archivos de vuelta.
- Si hay archivos de OneDrive que están solo en la nube, hace falta internet.

## Antes de formatear una PC en uso

- Hacé la copia con `COPIA-DE-SEGURIDAD.bat` (abajo).
- Corré `0-RELEVAR.bat` y confirmá que dice "Respaldo listo".
- Escribile a MacWinLin (macwinlincps@gmail.com) para saber cómo activar NEGA 5.5.0 después de formatear.
- Confirmá que tenés las cuentas y claves de la tabla.

## Si una descarga falla

El script dice de qué página bajarlo. Guardalo en `Instaladores\Extra` y se instala junto con los demás. Las versiones y direcciones están al principio de `instalador.ps1`.
