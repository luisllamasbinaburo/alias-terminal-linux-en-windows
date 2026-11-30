@echo off
:: cat files...   ->  type   (without files it reads from the pipe)
setlocal
if "%~1"=="" findstr "^" & exit /b
:next
set "f=%~1"
if not defined f exit /b
type "%f:/=\%"
shift
goto next
