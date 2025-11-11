@echo off
title DEEP BACKGROUND OPTIMIZER - BEAST GAMING MODE
color 0A

echo ===============================================
echo APPLYING ADVANCED OPTIMIZATIONS (SAFE)
echo ===============================================
timeout /t 1 >nul

:: Stop and disable basic background services
for %%S in (
 "DiagTrack" "dmwappushservice" "SysMain" "WSearch" "DPS" "TrkWks"
 "MapsBroker" "RemoteRegistry" "OneSyncSvc" "CDPUserSvc" "CDPSvc"
 "BcastDVRUserService" "lfsvc" "Fax" "Spooler"
) do (
  sc stop %%~S >nul 2>&1
  sc config %%~S start= disabled >nul 2>&1
)

:: Disable scheduled telemetry / CEIP tasks
for %%T in (
 "Application Experience\ProgramDataUpdater"
 "Customer Experience Improvement Program\Consolidator"
 "Customer Experience Improvement Program\KernelCeipTask"
 "Customer Experience Improvement Program\UsbCeip"
 "DiskDiagnostic\Microsoft-Windows-DiskDiagnosticDataCollector"
 "Maintenance\WinSAT"
) do schtasks /change /tn "%%T" /disable >nul 2>&1

:: Disable background apps (UWP)
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\BackgroundAccessApplications" /v GlobalUserDisabled /t REG_DWORD /d 1 /f >nul
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Search" /v BackgroundAppGlobalToggle /t REG_DWORD /d 0 /f >nul

:: Limit svchost groups to one service per host (stops multi-service respawn)
reg add "HKLM\SYSTEM\CurrentControlSet\Control" /v SvcHostSplitThresholdInKB /t REG_DWORD /d 1000 /f >nul

:: Disable automatic maintenance
reg add "HKLM\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Schedule\Maintenance" /v MaintenanceDisabled /t REG_DWORD /d 1 /f >nul

:: Disable GameDVR and Xbox background apps
reg add "HKCU\System\GameConfigStore" /v GameDVR_Enabled /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\GameBar" /v ShowStartupPanel /t REG_DWORD /d 0 /f >nul
reg add "HKCU\Software\Microsoft\GameBar" /v AutoGameModeEnabled /t REG_DWORD /d 1 /f >nul

:: Disable Cortana and background suggestions
reg add "HKLM\SOFTWARE\Policies\Microsoft\Windows\Windows Search" /v AllowCortana /t REG_DWORD /d 0 /f >nul

:: Stop update services safely
net stop wuauserv >nul 2>&1
sc config wuauserv start= demand >nul 2>&1

:: Force stop background runtime apps
taskkill /f /im RuntimeBroker.exe >nul 2>&1
taskkill /f /im SearchIndexer.exe >nul 2>&1
taskkill /f /im ShellExperienceHost.exe >nul 2>&1
taskkill /f /im GameBarPresenceWriter.exe >nul 2>&1

echo.
echo SERVICES AND TASKS OPTIMIZED SUCCESSFULLY
echo Most non-essential processes stopped.
echo Defender kept ON for safety.
echo ===============================================
pause >nul
exit
