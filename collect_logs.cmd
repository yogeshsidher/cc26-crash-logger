@echo off
title CC26 Crash Report Collector
set "SCRIPT_DIR=%~dp0"
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
set "LOG_DIR=%SCRIPT_DIR%\cc26_logs"
if not exist "%LOG_DIR%" (
    echo [INFO] No cc26_logs folder found in: "%SCRIPT_DIR%"
    echo Run this inside your Cricket Captain 2026 folder after a crash.
    pause
    exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$ld = '%LOG_DIR%'; $out = Join-Path $ld 'cc26_crash_report.zip'; $tmp = Join-Path $env:TEMP ('cc26_crash_report_' + [guid]::NewGuid().ToString('N') + '.zip'); Add-Type -AssemblyName System.IO.Compression; Add-Type -AssemblyName System.IO.Compression.FileSystem; $fs = [IO.File]::Open($tmp,'Create','ReadWrite','None'); $z = New-Object IO.Compression.ZipArchive($fs,'Create',$false); Get-ChildItem -Path $ld -File | Where-Object { $_.Extension -ne '.zip' } | ForEach-Object { $e = $z.CreateEntry($_.Name,'Optimal'); $is = [IO.File]::Open($_.FullName,'Open','Read','ReadWrite'); $os = $e.Open(); $is.CopyTo($os); $os.Dispose(); $is.Dispose() }; $z.Dispose(); $fs.Dispose(); if (Test-Path $out) { Remove-Item $out -Force }; Move-Item $tmp $out -Force; Write-Host ('Saved: ' + $out)"
echo Done! Please upload cc26_logs\cc26_crash_report.zip to your bug report.
pause
