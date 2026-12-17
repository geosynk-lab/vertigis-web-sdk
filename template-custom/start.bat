@echo off
setlocal enabledelayedexpansion
rem Usage: start.bat                 normal dev server
rem        start.bat remote          pull first, then re-check the remote while the server runs
rem        start.bat remote <branch>
rem        set PORT=3101 first to use exactly this port (fails if it is taken)
rem
rem Without PORT, the server uses 3001 (the port registered for ArcGIS sign-in), or the first free port from 3000 up
rem if 3001 is taken. This script never stops other servers, so several copies can run side by side.
rem
rem Values that you do not give on the command line come from project.config:
rem   REMOTE_SYNC, REMOTE_BRANCH, REMOTE_INTERVAL. See project.config for the description of each value.
cd /d "%~dp0"
call scripts\load-config.bat
set "REMOTE_MODE="
if /i "%~1"=="remote" set "REMOTE_MODE=1"
if /i "!CFG_REMOTE_SYNC!"=="true" set "REMOTE_MODE=1"
set "SYNC_INTERVAL=!CFG_REMOTE_INTERVAL!"
if "!SYNC_INTERVAL!"=="" set "SYNC_INTERVAL=5"
rem Find the port. The check binds it the same way as the dev server (0.0.0.0).
set "REQUESTED_PORT=!PORT!"
set "PORT_CANDIDATES=!PORT!"
set "PORT="
if not defined REQUESTED_PORT (
    set "PORT_CANDIDATES=3001"
    for /l %%P in (3000,1,3099) do set "PORT_CANDIDATES=!PORT_CANDIDATES! %%P"
)
for %%P in (!PORT_CANDIDATES!) do if not defined PORT (
    node -e "const p = +process.argv[1]; p > 0 || process.exit(1); require('net').createServer().once('error', () => process.exit(1)).listen(p, '0.0.0.0', () => process.exit(0))" %%P 2>nul
    if not errorlevel 1 set "PORT=%%P"
)
if not defined PORT (
    if defined REQUESTED_PORT (
        echo [ERROR] Port !REQUESTED_PORT! is not valid or not available. Stop the process that uses it, or set PORT to another port.
    ) else (
        echo [ERROR] No free port from 3000 to 3099. Set PORT to a free port.
    )
    exit /b 1
)
if not defined REQUESTED_PORT if not "!PORT!"=="3001" echo [INFO] Port 3001 is taken. Using port !PORT!. ArcGIS sign-in works only on origins registered in the portal.
echo ========================================================
echo   VertiGIS Studio Web SDK Development Server
echo   Serving: https://localtest.me:!PORT! ^& https://localhost:!PORT!
echo ========================================================
if exist "certs\generate-cert.bat" (
    call "certs\generate-cert.bat"
)
if defined REMOTE_MODE (
    set "SYNC_BRANCH="
    if /i "%~1"=="remote" set "SYNC_BRANCH=%~2"
    if "!SYNC_BRANCH!"=="" set "SYNC_BRANCH=!CFG_REMOTE_BRANCH!"
    if "!SYNC_BRANCH!"=="" for /f %%b in ('git rev-parse --abbrev-ref HEAD') do set SYNC_BRANCH=%%b
    echo Remote mode: pulling origin/!SYNC_BRANCH! and re-checking every !SYNC_INTERVAL!s...
    git pull --ff-only origin !SYNC_BRANCH!
    start "git-sync-!PORT!" /min cmd /c "scripts\remote-sync.bat !SYNC_BRANCH! !SYNC_INTERVAL!"
)
echo Starting development server (npm start)...
call npm start
if defined REMOTE_MODE taskkill /FI "WINDOWTITLE eq git-sync-!PORT!*" /F >nul 2>&1
