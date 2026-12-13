@echo off
title CC26 Crash Report Collector
if not exist "cc26_logs\diag_trace.log" if not exist "cc26_logs\last_crash.txt" (
    echo [INFO] No cc26_logs found in this folder.
    echo Run this inside your Cricket Captain 2026 folder after a crash.
    pause
    exit /b 1
)
powershell -NoProfile -Command "Compress-Archive -Path 'cc26_logs\diag_trace.log','cc26_logs\last_crash.txt' -DestinationPath 'cc26_crash_report.zip' -Force" 2>nul
echo Created cc26_crash_report.zip! Please attach it to your bug report.
pause
