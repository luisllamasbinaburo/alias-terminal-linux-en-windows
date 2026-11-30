@echo off
:: wget URL...  |  wget -O file URL   ->  curl (the one that comes with Windows)
setlocal
set "curl=%SystemRoot%\System32\curl.exe"
if not "%~1"=="-O" goto plain
"%curl%" -fL -o "%~2" "%~3"
exit /b
:plain
"%curl%" -fL --remote-name-all %*
