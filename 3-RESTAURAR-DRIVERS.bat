@echo off
rem DESPUES de formatear: reinstala los drivers respaldados.
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)
pnputil /add-driver "%~dp0Relevamiento\*.inf" /subdirs /install
pause
