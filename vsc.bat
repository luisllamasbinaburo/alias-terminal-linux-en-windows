@echo off
:: vsc [path]   Opens VS Code in the current folder (or in the given path)
if "%~1"=="" (call code .) else (call code %*)
