@echo off
rem Lanzador Windows para sc survival win lin (delega en el .ps1 de esta carpeta)
setlocal
powershell -ExecutionPolicy Bypass -File "%~dp0sc-survival-win-lin.ps1" %*
exit /b %ERRORLEVEL%
