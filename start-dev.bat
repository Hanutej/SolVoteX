@echo off
title SolVoteX - Local Dev Launcher
color 0A

echo ================================================
echo       SolVoteX - Local Development Setup
echo ================================================
echo.

echo [1/5] Starting MongoDB on port 27017...
if not exist "C:\data\db" mkdir "C:\data\db"
start "SolVoteX MongoDB" cmd /k "\"C:\Program Files\MongoDB\Server\8.2\bin\mongod.exe\" --dbpath C:\data\db"

echo Waiting 4 seconds for MongoDB to initialize...
timeout /t 4 /nobreak >nul

echo.
echo [2/5] Installing Frontend dependencies...
call npm install --legacy-peer-deps
if %errorlevel% neq 0 (
    echo ERROR: Frontend npm install failed!
    pause
    exit /b 1
)

echo.
echo [3/5] Installing Backend dependencies...
cd backend
call npm install --legacy-peer-deps
if %errorlevel% neq 0 (
    echo ERROR: Backend npm install failed!
    pause
    exit /b 1
)
cd ..

echo.
echo [4/5] Starting Backend server (internal - port 5000)...
start "SolVoteX Backend" cmd /k "cd /d "%~dp0backend" && npx ts-node index.ts"

echo Waiting 5 seconds for backend to initialize...
timeout /t 5 /nobreak >nul

echo.
echo [5/5] Starting Frontend on http://localhost:3000 ...
start "SolVoteX Frontend" cmd /k "cd /d "%~dp0" && npx next dev"

echo.
echo ================================================
echo  SolVoteX is launching!
echo.
echo  Open your browser and go to:
echo  >>> http://localhost:3000 <<<
echo.
echo  All pages and API calls are served from
echo  a single address - no need to touch port 5000.
echo ================================================
echo.
echo 3 windows opened: MongoDB, Backend, Frontend
echo.

timeout /t 8 /nobreak >nul
start "" "http://localhost:3000"
pause
