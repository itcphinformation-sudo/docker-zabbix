@echo off
setlocal EnableExtensions
chcp 65001 >nul

:: Zabbix Agent Windows installer (.bat)
:: Double-click to install. Asks for Admin if needed.

set "SERVER=192.168.5.253"
set "HOSTNAME=%COMPUTERNAME%"
set "LISTENPORT=10050"
set "PORTAL_PORT=3071"
set "MSI_NAME=zabbix_agent-windows-amd64.msi"
set "MSI_PATH=%TEMP%\%MSI_NAME%"
set "CDN_URL=https://cdn.zabbix.com/zabbix/binaries/stable/7.0/latest/zabbix_agent-7.0-latest-windows-amd64-openssl.msi"

:: Optional args: install-agent-windows.bat [ServerIP] [Hostname]
if not "%~1"=="" set "SERVER=%~1"
if not "%~2"=="" set "HOSTNAME=%~2"

set "LOCAL_URL=http://%SERVER%:%PORTAL_PORT%/files/%MSI_NAME%"

:: Elevate to Administrator
net session >nul 2>&1
if errorlevel 1 (
  echo Requesting Administrator permission...
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -ArgumentList @('%SERVER%','%HOSTNAME%') -Verb RunAs"
  exit /b
)

echo ========================================
echo  Zabbix Agent Installer
echo ========================================
echo  Server   : %SERVER%
echo  Hostname : %HOSTNAME%
echo  Port     : %LISTENPORT%
echo ========================================
echo.

if exist "%MSI_PATH%" del /f /q "%MSI_PATH%" >nul 2>&1

echo [1/4] Downloading MSI from local portal...
echo       %LOCAL_URL%
call :download "%LOCAL_URL%" "%MSI_PATH%"
if errorlevel 1 (
  echo       Local portal failed, trying official CDN...
  call :download "%CDN_URL%" "%MSI_PATH%"
  if errorlevel 1 (
    echo ERROR: download failed from both portal and CDN.
    pause
    exit /b 1
  )
)

call :validate_msi "%MSI_PATH%"
if errorlevel 1 (
  echo ERROR: downloaded file is not a valid MSI ^(corrupt or incomplete^).
  echo This usually causes msiexec error 1620.
  pause
  exit /b 1
)

echo [2/4] Installing...
msiexec /i "%MSI_PATH%" /qn /norestart SERVER=%SERVER% SERVERACTIVE=%SERVER% HOSTNAME=%HOSTNAME% LISTENPORT=%LISTENPORT% ENABLEPATH=1
set "MSI_EXIT=%ERRORLEVEL%"
if not "%MSI_EXIT%"=="0" if not "%MSI_EXIT%"=="3010" (
  echo ERROR: msiexec failed with code %MSI_EXIT%
  echo Tip: delete "%MSI_PATH%" and run again.
  pause
  exit /b 1
)

echo [3/4] Opening firewall TCP %LISTENPORT%...
netsh advfirewall firewall delete rule name="Zabbix Agent" >nul 2>&1
netsh advfirewall firewall add rule name="Zabbix Agent" dir=in action=allow protocol=TCP localport=%LISTENPORT% >nul

echo [4/4] Starting service...
net stop "Zabbix Agent" >nul 2>&1
net start "Zabbix Agent" >nul 2>&1

echo.
echo Done.
echo Next: open Zabbix UI and create host
echo   Host name : %HOSTNAME%
echo   Agent IP  : ^(IP of this PC^)
echo   Port      : %LISTENPORT%
echo   Template  : Windows by Zabbix agent
echo.
pause
endlocal
exit /b 0

:: ---------- helpers ----------
:download
set "URL=%~1"
set "OUT=%~2"
where curl >nul 2>&1
if not errorlevel 1 (
  curl.exe -fsSL "%URL%" -o "%OUT%"
  if not errorlevel 1 if exist "%OUT%" exit /b 0
)
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$ProgressPreference='SilentlyContinue'; try { Invoke-WebRequest -Uri '%URL%' -OutFile '%OUT%' -UseBasicParsing; if (-not (Test-Path '%OUT%')) { exit 1 } } catch { Write-Host $_; exit 1 }"
exit /b %ERRORLEVEL%

:validate_msi
set "FILE=%~1"
if not exist "%FILE%" exit /b 1
for %%A in ("%FILE%") do set "SIZE=%%~zA"
if not defined SIZE exit /b 1
if %SIZE% LSS 1000000 (
  echo       File too small: %SIZE% bytes
  exit /b 1
)
powershell -NoProfile -Command ^
  "$b=[IO.File]::ReadAllBytes('%FILE%')[0..3]; if ($b[0]-ne 0xD0 -or $b[1]-ne 0xCF -or $b[2]-ne 0x11 -or $b[3]-ne 0xE0) { exit 1 }; Write-Host ('       OK: {0:N0} bytes' -f (Get-Item '%FILE%').Length)"
exit /b %ERRORLEVEL%
