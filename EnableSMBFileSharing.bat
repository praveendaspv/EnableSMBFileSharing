
@echo off
setlocal EnableExtensions
title SMB File Sharing Configuration
color 0A

echo ==========================================
echo     SMB FILE SHARING CONFIGURATION
echo ==========================================
echo.

:: Check administrator privileges
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo [ERROR] Administrator privileges required.
    echo Right-click this BAT file and select Run as administrator.
    echo.
    pause
    exit /b 1
)

echo [1/4] Setting registry configuration...

set "REGKEY=HKLM\SYSTEM\CurrentControlSet\Services\LanmanServer\Parameters"

reg add "%REGKEY%" /v EnableAuthenticateUserSharing /t REG_DWORD /d 1 /f

if %errorlevel% equ 0 (
    echo [SUCCESS] EnableAuthenticateUserSharing = 1
) else (
    echo [FAILED] Registry modification failed.
)

echo.
echo [2/4] Checking SMB 1.0/CIFS feature...

dism /online /Get-FeatureInfo /FeatureName:SMB1Protocol | findstr /i "State"

echo.
echo [3/4] Installing SMB 1.0/CIFS File Sharing Support...
echo This may take several minutes.
echo.

dism /online /Enable-Feature /FeatureName:SMB1Protocol /All /NoRestart

if %errorlevel% equ 0 (
    echo.
    echo [SUCCESS] SMB 1.0/CIFS feature installation completed.
) else (
    echo.
    echo [FAILED] SMB 1.0 installation failed.
    echo Check Windows Update, component store and company policies.
)

echo.
echo [4/4] Verifying configuration...
echo.

reg query "%REGKEY%" /v EnableAuthenticateUserSharing

echo.
dism /online /Get-FeatureInfo /FeatureName:SMB1Protocol | findstr /i "State"

echo.
echo ==========================================
echo          CONFIGURATION FINISHED
echo ==========================================
echo.
echo A restart may be required to apply changes.
echo.

choice /c YN /m "Do you want to restart the computer now"

if errorlevel 2 goto END
if errorlevel 1 shutdown /r /t 10

:END
echo.
echo Script completed.
pause
endlocal
