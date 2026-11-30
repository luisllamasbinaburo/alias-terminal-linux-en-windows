@echo off
:: myip   Public IP (asks ifconfig.me)
"%SystemRoot%\System32\curl.exe" -s https://ifconfig.me
echo.
