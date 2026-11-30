@echo off
:: unzip archive [-d destination]   Extracts zip, tar and tar.gz with the tar that comes with Windows
setlocal
if "%~1"=="" (echo usage: unzip archive [-d destination]) & exit /b 1
set "archive=%~1"
set "dest=."
if /i "%~2"=="-d" set "dest=%~3"
if not defined dest set "dest=."
set "archive=%archive:/=\%"
set "dest=%dest:/=\%"
if not exist "%dest%\" mkdir "%dest%"
"%SystemRoot%\System32\tar.exe" -xf "%archive%" -C "%dest%"
