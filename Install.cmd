@echo off
call "%~dp0Setup.cmd" install
if errorlevel 1 echo Installation did not complete.
pause
