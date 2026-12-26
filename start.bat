@echo off
setlocal
title ObsidianAuth Platform

echo ===================================================
echo           Starting ObsidianAuth Platform
echo ===================================================
echo.

:: Ensure Node.js and npm paths are included
set "PATH=%PATH%;C:\Program Files\nodejs;%LOCALAPPDATA%\Programs\nodejs;%APPDATA%\npm"

where node >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Node.js is not recognized.
    echo Please ensure Node.js is installed from https://nodejs.org/
    echo.
    pause
    exit /b 1
)

:: Navigate to backend folder
cd /d "%~dp0backend"

if not exist node_modules (
    echo [INFO] Installing backend dependencies...
    call npm.cmd install
    if %ERRORLEVEL% NEQ 0 (
        echo [ERROR] Failed to install dependencies.
        pause
        exit /b 1
    )
)

echo [INFO] Starting ObsidianAuth server...
echo Access the app at: http://localhost:5000/
echo.

node server.js
if %ERRORLEVEL% NEQ 0 (
    echo.
    echo [ERROR] Server exited with an error.
    pause
)
