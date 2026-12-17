@echo off
setlocal
set "ROOT=%~dp0"

echo Starting District Ticket Tracker...
start "District Ticket Tracker" /D "%ROOT%." cmd /k ""%ROOT%.venv\Scripts\ticketwatch.exe" run"

echo District Ticket Tracker launched in a separate window.
endlocal
