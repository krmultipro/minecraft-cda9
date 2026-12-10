@echo off
setlocal
powershell.exe -NoProfile -STA -ExecutionPolicy RemoteSigned -File "%~dp0Jouer-Windows.ps1"
if not errorlevel 1 exit /b 0
pause
exit /b 1
