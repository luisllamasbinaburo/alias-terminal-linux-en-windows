@echo off
:: ps [folder]   Opens PowerShell, in the given folder if there is one
if "%~1"=="" (powershell -NoLogo) & exit /b
powershell -NoLogo -NoExit -Command "Set-Location -LiteralPath '%~1'"
