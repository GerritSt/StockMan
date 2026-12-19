@echo off
setlocal
powershell.exe -NoProfile -File "%~dp0Start-StockMan.local.ps1"
if errorlevel 1 (
    echo Setup stopped. Read the message above.
    pause
    exit /b 1
)
