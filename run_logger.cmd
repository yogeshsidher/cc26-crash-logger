@echo off
title CC26 Background Crash Logger
set "LOG_DIR=%~dp0"
if "%LOG_DIR:~-1%"=="\" set "LOG_DIR=%LOG_DIR:~0,-1%"
if not exist "%LOG_DIR%\cc26_logger_bg.ps1" (
    echo [ERROR] cc26_logger_bg.ps1 not found next to run_logger.cmd.
    pause
    exit /b 1
)
start "" powershell -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%LOG_DIR%\cc26_logger_bg.ps1" -GameDir "%LOG_DIR%"
exit /b 0
