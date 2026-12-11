@echo off
setlocal
echo ARGON Browser - Starte die automatische Installation ...
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -Command "$ErrorActionPreference='Stop'; try { $s = Invoke-RestMethod -Uri 'https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.ps1'; Invoke-Expression $s } catch { Write-Error $_; exit 1 }"
if errorlevel 1 (
  echo.
  echo ARGON konnte nicht installiert werden. Pruefe die Fehlermeldung oben.
  exit /b 1
)
exit /b 0
