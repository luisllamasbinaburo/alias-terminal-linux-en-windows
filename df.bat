@echo off
:: df   Used and free space on each drive
powershell -NoProfile -Command "Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Used -ne $null } | Format-Table Name, Root, @{n='Used (GB)';e={[math]::Round($_.Used/1GB,1)};a='right'}, @{n='Free (GB)';e={[math]::Round($_.Free/1GB,1)};a='right'}, @{n='Use%%';e={'{0:P0}' -f ($_.Used/($_.Used+$_.Free))};a='right'} -AutoSize"
