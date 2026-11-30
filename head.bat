@echo off
:: head [-n N | -N] [file]   First N lines (10 by default). Without file it reads from the pipe
setlocal
set "n=10"
:flags
set "arg=%~1"
if not defined arg goto run
if not "%arg:~0,1%"=="-" goto run
if "%arg%"=="-n" (set "n=%~2" & shift & shift & goto flags)
set "n=%arg:~1%"
shift
goto flags
:run
set "file=%~1"
if not defined file goto stdin
powershell -NoProfile -Command "Get-Content -LiteralPath '%file%' -TotalCount %n% -Encoding UTF8"
exit /b
:stdin
powershell -NoProfile -Command "$input | Select-Object -First %n%"
