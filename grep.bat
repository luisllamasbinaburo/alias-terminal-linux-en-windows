@echo off
:: grep [-i -v -n -l -r -E] pattern [files_or_folders...]   ->  findstr
:: Without files it reads from the pipe:  dir | grep txt
setlocal
set "opts="
set "recursive="
:flags
set "arg=%~1"
if not defined arg goto pattern
if not "%arg:~0,1%"=="-" goto pattern
if not "%arg:i=%"=="%arg%" set "opts=%opts% /i"
if not "%arg:v=%"=="%arg%" set "opts=%opts% /v"
if not "%arg:n=%"=="%arg%" set "opts=%opts% /n"
if not "%arg:l=%"=="%arg%" set "opts=%opts% /m"
if not "%arg:E=%"=="%arg%" set "opts=%opts% /r"
if not "%arg:r=%"=="%arg%" set "recursive=1"
shift
goto flags
:pattern
if "%~1"=="" (echo usage: grep [-i -v -n -l -r -E] pattern [files...]) & exit /b 2
set "pattern=%~1"
shift
set "files="
:files
if "%~1"=="" goto run
set "f=%~1"
set "f=%f:/=\%"
if defined recursive if exist "%f%\*" set "f=%f%\*"
set "files=%files% "%f%""
shift
goto files
:run
if defined recursive set "opts=%opts% /s"
if defined recursive if not defined files set files="*"
findstr %opts% /c:"%pattern%" %files%
