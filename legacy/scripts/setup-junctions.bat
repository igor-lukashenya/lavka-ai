@echo off
REM Legacy wrapper. Prefer scripts\pi-bootstrap.ps1.

set CR3W_DIR=%~dp0..

echo.
echo CR3W Pi bootstrap
powershell -NoProfile -ExecutionPolicy Bypass -File "%CR3W_DIR%\scripts\pi-bootstrap.ps1"
