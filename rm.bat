@echo off
:: rm [-r] [-f] files_or_folders...   (-r is needed to delete folders)
setlocal
set "recursive="
:flags
set "arg=%~1"
if not defined arg goto check
if not "%arg:~0,1%"=="-" goto check
if not "%arg:r=%"=="%arg%" set "recursive=1"
shift
goto flags
:check
if "%~1"=="" (echo usage: rm [-r] [-f] files_or_folders...) & exit /b 1
:next
set "target=%~1"
if not defined target exit /b
set "target=%target:/=\%"
for %%I in ("%target%") do set "full=%%~fI"
if "%full:~-2%"==":\" (echo rm: refusing to remove drive root "%full%") & exit /b 1
if not exist "%target%\*" goto file
if defined recursive (rmdir /s /q "%target%") else (echo rm: cannot remove "%target%": is a directory, use rm -r)
goto continue
:file
del /f /q "%target%"
:continue
shift
goto next
