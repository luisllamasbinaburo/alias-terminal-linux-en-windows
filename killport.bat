@echo off
:: killport port   Kills the process listening on that port
if "%~1"=="" (echo usage: killport port) & exit /b 1
powershell -NoProfile -Command "$ids = @(Get-NetTCPConnection -LocalPort %~1 -State Listen -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique); if (-not $ids) { Write-Host 'Nothing is listening on port %~1'; exit 1 }; foreach ($id in $ids) { $p = Get-Process -Id $id -ErrorAction SilentlyContinue; Write-Host ('Killing {0} (PID {1})' -f $p.ProcessName, $id); Stop-Process -Id $id -Force }"
