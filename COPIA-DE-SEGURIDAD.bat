@echo off
rem Copia los archivos personales a una carpeta con fecha. No borra nada.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0copia.ps1"
pause
