@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul 2>&1

:: ============================================================
::  NETWORK ANALYZER - Player Connection Diagnostic Tool
:: ============================================================
::  HOW TO USE:
::  1. Edit the settings below to match your server
::  2. Double-click this file to run
::  3. Share the generated log file with your server admin
:: ============================================================

:: ======================== SETTINGS ==========================
::  Change these values to match your server/target
:: ============================================================

set "TARGET_IP=127.0.0.1"
set "TARGET_DOMAIN=domain.com"
set "DNS_SERVER=8.8.8.8"
set "PING_COUNT=60"

::  Proxy IPs - Add proxy/relay IPs your players might route through
::  Separate multiple IPs with a space. Leave empty to skip proxy tests.
set "PROXY_IPS="

:: ============================================================
::  DO NOT EDIT BELOW THIS LINE
:: ============================================================

:: Setup log file with timestamp (using PowerShell for reliable formatting)
for /f %%I in ('powershell -nologo -noprofile -command "Get-Date -Format yyyy-MM-dd_HH-mm-ss"') do set "TIMESTAMP=%%I"
set "LOGFILE=%~dp0NetworkAnalyzer_Log_%TIMESTAMP%.txt"
set "TMPFILE=%TEMP%\netanalyzer_tmp.txt"

:: Set window title
title Network Analyzer - Diagnosing Connection...

:: Clear screen
cls

:: Initialize log file
echo Network Analyzer Log > "%LOGFILE%"
echo Generated: %DATE% %TIME% >> "%LOGFILE%"
echo. >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
echo          NETWORK ANALYZER - Connection Diagnostic >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
echo  Target IP:     %TARGET_IP% >> "%LOGFILE%"
echo  Target Domain: %TARGET_DOMAIN% >> "%LOGFILE%"
echo  DNS Server:    %DNS_SERVER% >> "%LOGFILE%"
echo  Ping Count:    %PING_COUNT% >> "%LOGFILE%"
if defined PROXY_IPS (echo  Proxy IPs:     %PROXY_IPS% >> "%LOGFILE%") else (echo  Proxy IPs:     None >> "%LOGFILE%")
echo ============================================================ >> "%LOGFILE%"
echo. >> "%LOGFILE%"

:: Terminal banner
echo.
echo  ============================================================
echo           NETWORK ANALYZER - Connection Diagnostic
echo  ============================================================
echo.
echo   Please wait while we diagnose your connection.
echo   This may take several minutes.
echo.
echo   All results will be saved to a log file.
echo   Please send the log file to your server administrator.
echo.
echo  ============================================================
echo.

:: ============================================================
:: TEST 1: System and Network Configuration
:: ============================================================
echo  [1/10] Collecting network configuration...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 1: System and Network Configuration >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
ipconfig /all >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 2: Ping Google - Baseline Internet Check
:: ============================================================
echo  [2/10] Checking internet connectivity...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 2: Internet Connectivity Baseline >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
ping -n 10 google.com >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 3: Ping Target Server IP (1 minute)
:: ============================================================
echo  [3/10] Testing server connection (1 minute)...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 3: Ping Target Server - IP: %TARGET_IP% >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
ping -n %PING_COUNT% %TARGET_IP% >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 4: Ping Target Server Domain (1 minute)
:: ============================================================
echo  [4/10] Testing server domain connection (1 minute)...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 4: Ping Target Server - Domain: %TARGET_DOMAIN% >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
ping -n %PING_COUNT% %TARGET_DOMAIN% >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 5: Proxy IP Connectivity
:: ============================================================
if not defined PROXY_IPS (
    echo  [5/10] No proxy IPs configured, skipping...
    echo ============================================================ >> "%LOGFILE%"
    echo  TEST 5: Proxy IP Connectivity - SKIPPED (none configured^) >> "%LOGFILE%"
    echo ============================================================ >> "%LOGFILE%"
    echo. >> "%LOGFILE%"
) else (
    echo  [5/10] Testing proxy connections...
    echo ============================================================ >> "%LOGFILE%"
    echo  TEST 5: Proxy IP Connectivity >> "%LOGFILE%"
    echo ============================================================ >> "%LOGFILE%"
    for %%P in (!PROXY_IPS!) do (
        echo --- Ping Proxy: %%P --- >> "%LOGFILE%"
        ping -n 20 %%P >> "%LOGFILE%" 2>&1
        echo. >> "%LOGFILE%"
        echo --- Traceroute Proxy: %%P --- >> "%LOGFILE%"
        tracert -d -w 3000 %%P >> "%LOGFILE%" 2>&1
        echo. >> "%LOGFILE%"
    )
    echo         Done.
)

:: ============================================================
:: TEST 6: DNS Resolution
:: ============================================================
echo  [6/10] Testing DNS resolution...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 6: DNS Resolution Test >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
echo --- Default DNS --- >> "%LOGFILE%"
nslookup %TARGET_DOMAIN% >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo --- Custom DNS: %DNS_SERVER% --- >> "%LOGFILE%"
nslookup %TARGET_DOMAIN% %DNS_SERVER% >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 7: Traceroute to Server
:: ============================================================
echo  [7/10] Tracing route to server (1-2 minutes)...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 7: Traceroute to Server %TARGET_IP% >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
tracert -d -w 3000 %TARGET_IP% >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 8: Route Table
:: ============================================================
echo  [8/10] Collecting route table...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 8: Route Table >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
route print >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 9: Active Connections
:: ============================================================
echo  [9/10] Checking active connections...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 9: Active Connections Summary >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
netstat -n -p tcp >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo         Done.

:: ============================================================
:: TEST 10: Pathping
:: ============================================================
echo  [10/10] Running detailed path analysis (3-5 minutes)...
echo ============================================================ >> "%LOGFILE%"
echo  TEST 10: Pathping to Server %TARGET_IP% >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
pathping -n -q 10 %TARGET_IP% >> "%LOGFILE%" 2>&1
echo. >> "%LOGFILE%"
echo          Done.

:: ============================================================
:: QUICK REFERENCE (log only)
:: ============================================================
echo ============================================================ >> "%LOGFILE%"
echo  QUICK REFERENCE - What To Look For >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
echo  - Packet Loss above 0%% = Connection instability >> "%LOGFILE%"
echo  - Ping above 100ms = High latency >> "%LOGFILE%"
echo  - Ping above 200ms = Very high latency, likely lag >> "%LOGFILE%"
echo  - Traceroute timeouts = Possible routing issue >> "%LOGFILE%"
echo  - DNS mismatch between default and custom = DNS issue >> "%LOGFILE%"
echo  - Pathping loss at specific hop = Problem at that network >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"
echo. >> "%LOGFILE%"

:: ============================================================
:: DONE
:: ============================================================
echo.
echo  ============================================================
echo   ALL TESTS COMPLETE
echo  ============================================================
echo.
echo   Log saved to:
echo   %LOGFILE%
echo.
echo   *** PLEASE SEND THIS LOG FILE TO YOUR SERVER ADMIN ***
echo.
echo   You can find it in the same folder as this script.
echo  ============================================================
echo.

echo ============================================================ >> "%LOGFILE%"
echo  DIAGNOSTICS COMPLETE >> "%LOGFILE%"
echo ============================================================ >> "%LOGFILE%"

:: Cleanup temp file
if exist "%TMPFILE%" del "%TMPFILE%"

echo  Press any key to exit...
pause >nul

endlocal
