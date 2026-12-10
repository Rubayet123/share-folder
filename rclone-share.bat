@echo off
setlocal
title rclone Share

REM ============================================================
REM  EDIT THESE SETTINGS
REM ============================================================
set "RCLONE_EXE=C:\Tools\rclone.exe"
set "SHARE_DIR=D:\Share"
REM  MODE can be: webdav (read/write), sftp (read/write), http (download only)
set "MODE=webdav"
set "PORT=8080"
set "SHARE_USER=admin"
set "SHARE_PASS=changeme"
REM  Avoid these characters in the password: %% ! & ^ " and spaces
REM ============================================================

:menu
cls
echo ==========================================
echo   rclone Share (%MODE%)
echo ==========================================
echo   Folder : %SHARE_DIR%
echo   Port   : %PORT%
call :status
echo.
echo   [1] Start
echo   [2] Stop
echo   [3] Show address to open on phone/laptop
echo   [4] Exit
echo.
set "choice="
set /p "choice=Choose 1-4: "

if "%choice%"=="1" goto start
if "%choice%"=="2" goto stop
if "%choice%"=="3" goto show_address
if "%choice%"=="4" goto end
goto menu

:start
if not exist "%RCLONE_EXE%" (
  echo.
  echo rclone.exe not found: %RCLONE_EXE%
  pause
  goto menu
)
if not exist "%SHARE_DIR%" (
  echo.
  echo Share folder not found: %SHARE_DIR%
  pause
  goto menu
)
taskkill /im rclone.exe /f >nul 2>&1
start "rclone Share" /min "%RCLONE_EXE%" serve %MODE% "%SHARE_DIR%" --addr :%PORT% --user %SHARE_USER% --pass %SHARE_PASS%
echo.
echo rclone started (%MODE%).
call :showip
pause
goto menu

:stop
REM  Note: this closes ALL running rclone.exe processes.
taskkill /im rclone.exe /f >nul 2>&1
echo.
echo rclone stopped.
pause
goto menu

:show_address
echo.
call :showip
pause
goto menu

:status
tasklist /fi "imagename eq rclone.exe" 2>nul | find /i "rclone.exe" >nul
if not errorlevel 1 (
  echo   Status : RUNNING
) else (
  echo   Status : stopped
)
exit /b

:showip
setlocal EnableDelayedExpansion
echo Use one of these addresses on another device (same WiFi):
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
  set "ip=%%a"
  set "ip=!ip: =!"
  if /i "%MODE%"=="sftp" (
    echo   sftp://!ip!:%PORT%
  ) else (
    echo   http://!ip!:%PORT%
  )
)
echo.
echo Login: %SHARE_USER% / %SHARE_PASS%
endlocal
exit /b

:end
endlocal
exit /b
