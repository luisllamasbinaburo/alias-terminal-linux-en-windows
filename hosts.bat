@echo off
:: hosts   Opens the hosts file in Notepad as administrator
powershell -NoProfile -Command "Start-Process notepad -ArgumentList '%SystemRoot%\System32\drivers\etc\hosts' -Verb RunAs"
