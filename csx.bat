@echo off
:: csx file[.cs|.csx]   Runs a C# script with csharprepl (a .cs file is copied to .csx first)
if /i "%~x1"==".cs" copy /y "%~dpn1.cs" "%~dpn1.csx" >nul
cmd /c csharprepl "%~dpn1.csx"
