@echo off
powershell.exe -NoProfile -STA -File "%~dp0Install.ps1"
if errorlevel 1 pause
