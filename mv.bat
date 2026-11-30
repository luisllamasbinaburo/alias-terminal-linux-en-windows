@echo off
:: mv [-f] source destination
setlocal
:flags
set "arg=%~1"
if not defined arg goto run
if not "%arg:~0,1%"=="-" goto run
shift
goto flags
:run
if "%~2"=="" (echo usage: mv source destination) & exit /b 1
set "src=%~1"
set "dst=%~2"
move /y "%src:/=\%" "%dst:/=\%"
