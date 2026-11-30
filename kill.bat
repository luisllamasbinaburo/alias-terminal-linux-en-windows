@echo off
:: kill [-9] PID_or_name...   ->  taskkill /f   ("kill 1234", "kill chrome", "kill -9 node.exe")
:: A name kills every process with that name, like killall
setlocal
if "%~1"=="" (echo usage: kill [-9] PID_or_name...) & exit /b 1
:next
set "arg=%~1"
if not defined arg exit /b
if "%arg:~0,1%"=="-" goto continue
echo %arg%| findstr /r "^[0-9][0-9]*$" >nul && goto pid
if /i "%arg:~-4%"==".exe" (taskkill /f /im "%arg%") else (taskkill /f /im "%arg%.exe")
goto continue
:pid
taskkill /f /pid %arg%
:continue
shift
goto next
