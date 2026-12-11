@echo off
setlocal
set "SCRIPT=%TEMP%\ARGON-Download.ps1"
set "URL=https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.ps1"
echo ARGON - Lade den Downloader ...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Invoke-WebRequest -UseBasicParsing -Uri '%URL%' -OutFile '%SCRIPT%'"
if errorlevel 1 (
  echo Fehler: Der Downloader konnte nicht geladen werden.
  exit /b 1
)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%SCRIPT%"
exit /b %errorlevel%
