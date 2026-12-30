@echo off
rem Open Skills installer for Windows. Double-click this file, or run it from Command Prompt.
rem It runs install.ps1 from the same folder. No admin rights, no network.
setlocal
set "PS=%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe"
if not exist "%PS%" set "PS=powershell"
"%PS%" -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" %*
exit /b %ERRORLEVEL%
