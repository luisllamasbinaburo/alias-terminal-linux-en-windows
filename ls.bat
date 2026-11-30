@echo off
:: ls [-a] [-l] [path]   ->  dir   (-a also shows hidden files)
setlocal
set "opts="
:flags
set "arg=%~1"
if not defined arg goto run
if not "%arg:~0,1%"=="-" goto run
if not "%arg:a=%"=="%arg%" set "opts=/a"
shift
goto flags
:run
set "target=%~1"
if not defined target (dir %opts%) & exit /b
dir %opts% "%target:/=\%"
