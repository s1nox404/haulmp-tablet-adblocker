@echo off
call "%~dp0Setup.cmd" remove
if errorlevel 1 echo Removal did not complete.
pause
