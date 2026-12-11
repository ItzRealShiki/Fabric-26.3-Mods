@echo off
setlocal
title ARGON - Zen-based Browser Source
powershell.exe -NoLogo -NoProfile -ExecutionPolicy Bypass -File "%~dp0Build-ARGON-Zen.ps1" %*
set "RESULT=%ERRORLEVEL%"
echo.
if "%RESULT%"=="0" (
  echo ARGON source step completed.
) else (
  echo ARGON source step failed. Exit code: %RESULT%
)
echo.
pause
exit /b %RESULT%
