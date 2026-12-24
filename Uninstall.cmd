@echo off
call "%~dp0Setup.cmd" remove
set "RESULT=%errorlevel%"
if not "%RESULT%"=="0" echo Removal did not complete.
pause
exit /b %RESULT%
