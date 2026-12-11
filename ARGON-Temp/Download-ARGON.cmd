@echo off
setlocal
title ARGON Browser - Update
echo.
echo  ARGON Browser - Update / Installation
echo  Suche nach dem neuesten Build ...
echo.
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression (Invoke-RestMethod -Uri 'https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.ps1')"
set "RESULT=%ERRORLEVEL%"
echo.
if "%RESULT%"=="0" (
    echo ARGON wurde erfolgreich installiert oder aktualisiert.
) else (
    echo Das Update ist fehlgeschlagen. Fehlercode: %RESULT%
)
echo.
pause
exit /b %RESULT%
