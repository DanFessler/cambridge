@echo off
rem Relays the Sony ZV-E10M2 into "OBS Virtual Camera" so DirectShow apps
rem (Zoom, OBS, etc.) can use it. Leave this window open while on calls.
cd /d "%~dp0"
set PYTHONIOENCODING=utf-8
".venv\Scripts\python.exe" relay\zv_relay.py
pause
