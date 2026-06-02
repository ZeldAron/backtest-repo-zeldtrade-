@echo off
title SPX Replay - Serveur LIVE
echo Demarrage du serveur SPX Replay...
start "" http://localhost:8765/
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0live_server.ps1"
pause
