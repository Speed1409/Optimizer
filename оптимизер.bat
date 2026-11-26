@echo off
title Automated Deep Cleanup
cls

:: AUTOMATIC LOGON REGISTRY INSTALLATION (No Admin Rights Required)
:: This block checks if the script is in the user registry. If not, it registers it automatically.
REG QUERY "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "AutoDeepCleaner" >nul 2>&1
if %errorlevel% neq 0 (
    echo [INFO] Registering script for automatic startup on logon...
    REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "AutoDeepCleaner" /t REG_SZ /d "\"%~dpnx0\"" /f >nul
    echo [INFO] Successfully registered! Script will now run automatically on next logon.
    echo.
    timeout /t 3 >nul
)

:: Automatically maximize the screen on execution
if not "%1" == "max" start /MAX cmd /c "%~0" max & exit/b

echo =======================================================================
echo              AUTOMATED CLEANUP PROCESS IS RUNNING
echo =======================================================================
echo.

:: 1. Stopping Windows Explorer, Search, and PowerToys Command Palette
echo [1/5] Stopping Explorer and PowerToys Command Palette...
taskkill /f /im explorer.exe >nul 2>&1
taskkill /f /im SearchHost.exe >nul 2>&1
taskkill /f /im StartMenuExperienceHost.exe >nul 2>&1
echo Desktop, Taskbar, and Command Palettes are hidden.
echo.

:: 2. Configuring Disk Cleanup Profiles
echo [2/5] Configuring Disk Cleanup profiles...
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Applets\Volume Caches\Active Setup Temp Folders" /v StateFlags0055 /t REG_DWORD /d 2 /f >nul
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Applets\Volume Caches\Downloaded Program Files" /v StateFlags0055 /t REG_DWORD /d 2 /f >nul
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Applets\Volume Caches\DirectX Shader Cache" /v StateFlags0055 /t REG_DWORD /d 2 /f >nul
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Applets\Volume Caches\Internet Cache Files" /v StateFlags0055 /t REG_DWORD /d 2 /f >nul
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Applets\Volume Caches\Recycle Bin" /v StateFlags0055 /t REG_DWORD /d 2 /f >nul
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Applets\Volume Caches\Temporary Files" /v StateFlags0055 /t REG_DWORD /d 2 /f >nul
REG ADD "HKCU\Software\Microsoft\Windows\CurrentVersion\Applets\Volume Caches\Thumbnail Cache" /v StateFlags0055 /t REG_DWORD /d 2 /f >nul

:: 3. Running Disk Cleanup
echo [3/5] Running Windows Disk Cleanup utility...
cleanmgr /sagerun:55

:: 4. Force Cleaning the User Temporary Folder
echo [4/5] Purging residual User Temporary files...
del /f /s /q "%temp%\*.*" >nul 2>&1
for /d %%p in ("%temp%\*") do rmdir /s /q "%%p" >nul 2>&1

echo.
echo =======================================================================
echo CLEANUP COMPLETED SUCCESSFULLY!
echo =======================================================================
echo.

:: 5. Restoring System Environment (Explorer and PowerToys)
echo [5/5] Restoring Windows Explorer and PowerToys...
start explorer.exe
echo System environment restored successfully.
echo.

echo Press any key to exit.
pause >nul
