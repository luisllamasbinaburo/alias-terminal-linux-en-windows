@echo off
:: open [file_or_folder_or_URL]   Opens it with its default app (the current folder if nothing is given)
setlocal
set "target=%~1"
if not defined target set "target=."
start "" "%target:/=\%"
