@echo off
setlocal
title Miniserve Share

REM ============================================================
REM  EDIT THESE SETTINGS
REM ============================================================
set "MINISERVE_EXE=C:\Tools\miniserve.exe"
set "SHARE_DIR=D:\Share"
set "PORT=8080"
set "SHARE_USER=admin"
set "SHARE_PASS=changeme"
REM  Avoid these characters in the password: %% ! & ^ " and spaces
REM ============================================================

:menu
cls
echo ==========================================
echo   Miniserve Share
echo ==========================================
echo   Folder : %SHARE_DIR%
echo   Port   : %PORT%
call :status
echo.
echo   [1] Start (opens a new window with a QR code)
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
if not exist "%MINISERVE_EXE%" (
  echo.
  echo miniserve.exe not found: %MINISERVE_EXE%
  pause
  goto menu
)
if not exist "%SHARE_DIR%" (
  echo.
  echo Share folder not found: %SHARE_DIR%
  pause
  goto menu
)
taskkill /im miniserve.exe /f >nul 2>&1
start "Miniserve Share" "%MINISERVE_EXE%" "%SHARE_DIR%" -p %PORT% -u -a %SHARE_USER%:%SHARE_PASS% --qrcode
echo.
echo Miniserve started in a new window (scan the QR code there).
call :showip
pause
goto menu

:stop
taskkill /im miniserve.exe /f >nul 2>&1
echo.
echo Miniserve stopped.
pause
goto menu

:show_address
echo.
call :showip
pause
goto menu

:status
tasklist /fi "imagename eq miniserve.exe" 2>nul | find /i "miniserve.exe" >nul
if not errorlevel 1 (
  echo   Status : RUNNING
) else (
  echo   Status : stopped
)
exit /b

:showip
setlocal EnableDelayedExpansion
echo Open one of these on another device (same WiFi):
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
  set "ip=%%a"
  set "ip=!ip: =!"
  echo   http://!ip!:%PORT%
)
echo.
echo Login: %SHARE_USER% / %SHARE_PASS%
endlocal
exit /b

:end
endlocal
exit /b
