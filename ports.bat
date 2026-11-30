@echo off
:: ports [port]   Listening ports and the process that owns each one
setlocal
set "filter="
if not "%~1"=="" set "filter=| Where-Object LocalPort -eq %~1"
powershell -NoProfile -Command "Get-NetTCPConnection -State Listen | Sort-Object LocalPort -Unique %filter% | Format-Table LocalAddress, LocalPort, @{n='PID';e={$_.OwningProcess}}, @{n='Process';e={(Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).ProcessName}} -AutoSize"
