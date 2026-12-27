@echo off
title Unofficial Audiomack desktop app uninstall
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "Get-Process Audiomack -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue; Start-Sleep -Milliseconds 800;" ^
  "Remove-Item (Join-Path ([Environment]::GetFolderPath('Programs')) 'Audiomack.lnk'), (Join-Path ([Environment]::GetFolderPath('Desktop')) 'Audiomack.lnk') -Force -ErrorAction SilentlyContinue;" ^
  "Remove-Item (Join-Path $env:LOCALAPPDATA 'AudiomackLite') -Recurse -Force -ErrorAction SilentlyContinue;" ^
  "Write-Host 'Unofficial Audiomack desktop app removed. If it is still pinned, right-click the taskbar icon -> Unpin.'"
echo.
pause
