@echo off
echo ===================================================
echo   Secure IoT System - Server Startup Script
echo ===================================================

echo 1. Starting Local Blockchain Node...
start "Blockchain Node (Keep Open)" cmd /k "cd blockchain && npx hardhat node"

echo Waiting 5 seconds for Blockchain to initialize...
timeout /t 5 >nul

echo 2. Deploying Smart Contract...
cd blockchain
call npx hardhat run scripts/deploy.js --network localhost

echo 3. Starting Backend Server...
cd ..
start "IoT Backend Server (Keep Open)" cmd /k "cd backend && node server.js"

echo ===================================================
echo   ✅ SYSTEM IS ONLINE
echo ===================================================
echo   - Blockchain: Running in new window
echo   - Backend: Running in new window (Port 3000)
echo.
echo   You can now run 'flutter run' in your mobile_app folder.
echo.
pause
