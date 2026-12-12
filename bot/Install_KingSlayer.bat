@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul
title KingSlayer installer
echo.
echo   KingSlayer installer
echo   ---------------------
echo.

set "KSDIR="

rem 1) the folder this file is in
if exist "%~dp0KingSlayer.exe" set "KSDIR=%~dp0"

rem 2) the places it is normally kept
if not defined KSDIR for %%D in (
  "%USERPROFILE%\Desktop\KingSlayer"
  "%USERPROFILE%\OneDrive\Desktop\KingSlayer"
  "%PUBLIC%\Desktop\KingSlayer"
  "%USERPROFILE%\Desktop\KingSlayer\KingSlayer"
  "C:\KingSlayer"
  "D:\KingSlayer"
) do if not defined KSDIR if exist "%%~D\KingSlayer.exe" set "KSDIR=%%~D"

rem 3) the running bot
if not defined KSDIR (
  for /f "usebackq delims=" %%P in (`powershell -NoProfile -Command "$ErrorActionPreference='SilentlyContinue'; (Get-Process KingSlayer | Where-Object { $_.Path } | Select-Object -First 1 -ExpandProperty Path)"`) do (
    if exist "%%~dpP\KingSlayer.exe" set "KSDIR=%%~dpP"
  )
)

rem 4) look for it under this user's folder, then on the whole drive
if not defined KSDIR (
  echo   Looking for KingSlayer.exe ...
  for /f "usebackq delims=" %%F in (`dir /s /b "%USERPROFILE%\KingSlayer.exe" 2^>nul`) do (
    if not defined KSDIR set "KSDIR=%%~dpF"
  )
)
if not defined KSDIR (
  echo   Still looking, on the whole of C: -- this takes a minute ...
  for /f "usebackq delims=" %%F in (`dir /s /b "C:\KingSlayer.exe" 2^>nul`) do (
    if not defined KSDIR set "KSDIR=%%~dpF"
  )
)

if not defined KSDIR (
  echo.
  echo   KingSlayer.exe was not found on this computer.
  echo   Put this file in the folder that holds KingSlayer.exe and run it again.
  echo.
  pause
  exit /b 1
)

rem strip a trailing backslash
if "%KSDIR:~-1%"=="\" set "KSDIR=%KSDIR:~0,-1%"
echo   Found: %KSDIR%
echo.

powershell -NoProfile -ExecutionPolicy Bypass -Command "$f = Join-Path $env:TEMP 'ks_install.ps1'; Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/AHMED54-AA/AhmedChico/main/bot/install_kingslayer.ps1?v=%RANDOM%%RANDOM%' -OutFile $f; & $f '%KSDIR%'"

endlocal
exit /b 0
