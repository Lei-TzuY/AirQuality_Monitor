@echo off
chcp 65001 >nul
echo 正在執行專案打包...
powershell -ExecutionPolicy Bypass -File "%~dp0package_project.ps1"
pause
