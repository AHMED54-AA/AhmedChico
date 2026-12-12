@echo off
setlocal
echo Installing the newest KingSlayer...
powershell -NoProfile -ExecutionPolicy Bypass -Command "iwr -UseBasicParsing 'https://raw.githubusercontent.com/AHMED54-AA/AhmedChico/main/bot/install_kingslayer.ps1' -OutFile \"%TEMP%\ksinst.ps1\"; & \"%TEMP%\ksinst.ps1\" \"%~dp0\""
echo.
pause
