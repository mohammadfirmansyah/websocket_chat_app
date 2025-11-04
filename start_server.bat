@echo off
REM Start server script for Windows

echo Starting ChatHub Server...
cd /d "%~dp0server"
npm start
