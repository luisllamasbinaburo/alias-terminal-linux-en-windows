@echo off
:: touch files...   Creates the file, or updates its date if it already exists (never empties it)
setlocal
if "%~1"=="" (echo usage: touch files...) & exit /b 1
:next
set "f=%~1"
if not defined f exit /b
set "f=%f:/=\%"
if exist "%f%" (copy /b "%f%"+,, "%f%" >nul) else (type nul > "%f%")
shift
goto next
