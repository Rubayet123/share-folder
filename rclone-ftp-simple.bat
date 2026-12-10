@echo off
setlocal EnableDelayedExpansion
title rclone FTP Share

set "FOLDER=F:\Share"
set "PORT=8021"
set "USER=admin"
set "PASS=yourpass"

echo Open one of these on another device (same WiFi):
for /f "tokens=2 delims=:" %%a in ('ipconfig ^| findstr /c:"IPv4"') do (
  set "ip=%%a"
  set "ip=!ip: =!"
  echo   ftp://!ip!:%PORT%
)
echo.
echo Login: %USER% / %PASS%
echo Press Ctrl+C to stop.
echo.

rclone serve ftp "%FOLDER%" --addr :%PORT% --user %USER% --pass %PASS%
pause
