@echo off
REM Quick test script for Khetmitra Sensor API
REM This batch file sends test data to the sensor API

setlocal enabledelayedexpansion

echo ============================================
echo  Khetmitra Sensor API Test Script
echo ============================================
echo.

:MENU
echo.
echo Choose an option:
echo 1. Send custom sensor data
echo 2. Get latest readings
echo 3. Get sensor history
echo 4. Add random mock data
echo 5. Open test page in browser
echo 6. Exit
echo.

set /p choice="Enter your choice (1-6): "

if "%choice%"=="1" goto CUSTOM
if "%choice%"=="2" goto LATEST
if "%choice%"=="3" goto HISTORY
if "%choice%"=="4" goto MOCK
if "%choice%"=="5" goto BROWSER
if "%choice%"=="6" goto END
goto MENU

:CUSTOM
echo.
echo Enter sensor values:
set /p temp="Temperature (°C) [default: 28.5]: "
if "!temp!"=="" set temp=28.5

set /p humidity="Humidity (%% [default: 65]: "
if "!humidity!"=="" set humidity=65

set /p soil="Soil Moisture (%% [default: 52]: "
if "!soil!"=="" set soil=52

set /p sunlight="Sunlight (%% [default: 78]: "
if "!sunlight!"=="" set sunlight=78

set /p farmId="Farm ID [default: farm-001]: "
if "!farmId!"=="" set farmId=farm-001

echo.
echo Sending data...
powershell -Command "Invoke-RestMethod -Uri 'http://localhost:3000/api/sensors' -Method POST -Headers @{'Content-Type'='application/json'} -Body '{\"temperature\":!temp!,\"humidity\":!humidity!,\"soilMoisture\":!soil!,\"sunlight\":!sunlight!,\"farmId\":\"!farmId!\"}' | ConvertTo-Json"
echo.
echo ✓ Data sent successfully!
goto MENU

:LATEST
echo.
echo Fetching latest sensor data...
powershell -Command "Invoke-RestMethod -Uri 'http://localhost:3000/api/sensors' -Method GET | ConvertTo-Json"
echo.
goto MENU

:HISTORY
echo.
echo Fetching sensor history...
powershell -Command "Invoke-RestMethod -Uri 'http://localhost:3000/api/sensors/history' -Method GET | ConvertTo-Json"
echo.
goto MENU

:MOCK
echo.
echo Adding mock data...
powershell -Command "Invoke-RestMethod -Uri 'http://localhost:3000/api/sensors/mock' -Method POST | ConvertTo-Json"
echo.
echo ✓ Mock data added!
goto MENU

:BROWSER
echo.
echo Opening test page in default browser...
start http://localhost:3000/test
goto MENU

:END
echo.
echo Thank you for using Khetmitra!
echo.
pause
