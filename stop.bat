@echo off
echo Stopping District Ticket Tracker...
taskkill /FI "WINDOWTITLE eq District Ticket Tracker*" /T /F >nul 2>&1
powershell -NoProfile -Command "Get-CimInstance Win32_Process | Where-Object { $_.CommandLine -like '*district-ticket-tracker*' -and $_.Name -match 'python|ticketwatch' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"
echo District Ticket Tracker stopped.
