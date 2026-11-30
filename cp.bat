@echo off
:: cp [-r] source destination   (-r is needed to copy folders)
setlocal
set "recursive="
:flags
set "arg=%~1"
if not defined arg goto run
if not "%arg:~0,1%"=="-" goto run
if not "%arg:r=%"=="%arg%" set "recursive=1"
if not "%arg:a=%"=="%arg%" set "recursive=1"
shift
goto flags
:run
if "%~2"=="" (echo usage: cp [-r] source destination) & exit /b 1
set "src=%~1"
set "dst=%~2"
set "src=%src:/=\%"
set "dst=%dst:/=\%"
if not exist "%src%\*" goto file
if not defined recursive (echo cp: "%src%" is a directory, use cp -r) & exit /b 1
:: Like Linux: copying a folder into an existing folder puts it inside
for %%I in ("%src%\.") do set "name=%%~nxI"
if exist "%dst%\*" set "dst=%dst%\%name%"
xcopy "%src%" "%dst%" /e /i /h /k /y /q
exit /b
:file
copy /y "%src%" "%dst%"
