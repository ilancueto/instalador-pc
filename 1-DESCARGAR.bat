@echo off
rem Baja los instaladores oficiales a la carpeta Instaladores.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0instalador.ps1" -Modo Descargar
pause
