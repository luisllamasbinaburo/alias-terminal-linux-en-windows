@echo off
:: tail [-f] [-n N | -N] [file]   Last N lines (10 by default). -f keeps following the file (Ctrl+C to stop)
setlocal
set "n=10"
set "follow="
:flags
set "arg=%~1"
if not defined arg goto run
if not "%arg:~0,1%"=="-" goto run
if "%arg%"=="-n" (set "n=%~2" & shift & shift & goto flags)
if /i "%arg%"=="-f" (set "follow=-Wait" & shift & goto flags)
set "n=%arg:~1%"
shift
goto flags
:run
set "file=%~1"
if not defined file goto stdin
powershell -NoProfile -Command "Get-Content -LiteralPath '%file%' -Tail %n% -Encoding UTF8 %follow%"
exit /b
:stdin
powershell -NoProfile -Command "$input | Select-Object -Last %n%"
