@echo off
setlocal
title Dufs Share

REM ============================================================
REM  EDIT THESE SETTINGS
REM ============================================================
set "DUFS_EXE=C:\Tools\dufs.exe"
set "SHARE_DIR=D:\Share"
set "PORT=8080"
set "SHARE_USER=admin"
set "SHARE_PASS=changeme"
REM  Avoid these characters in the password: %% ! & ^ " and spaces
REM ============================================================

:menu
cls
echo ==========================================
echo   Dufs Share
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
if not exist "%DUFS_EXE%" (
  echo.
  echo dufs.exe not found: %DUFS_EXE%
  pause
  goto menu
)
if not exist "%SHARE_DIR%" (
  echo.
  echo Share folder not found: %SHARE_DIR%
  pause
  goto menu
)
taskkill /im dufs.exe /f >nul 2>&1
start "Dufs Share" /min "%DUFS_EXE%" "%SHARE_DIR%" -A -p %PORT% --auth %SHARE_USER%:%SHARE_PASS%@/:rw
echo.
echo Dufs started.
call :showip
pause
goto menu

:stop
taskkill /im dufs.exe /f >nul 2>&1
echo.
echo Dufs stopped.
pause
goto menu

:show_address
echo.
call :showip
pause
goto menu

:status
tasklist /fi "imagename eq dufs.exe" 2>nul | find /i "dufs.exe" >nul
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
