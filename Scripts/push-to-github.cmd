@echo off
setlocal

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0push-to-github.ps1" -CommitMessage "Publish ChatGPT web shell"
if errorlevel 1 (
  echo.
  echo Publishing stopped. Copy the complete output and send it to Codex.
) else (
  echo.
  echo Publishing completed. Open GitHub Actions and run Build iOS IPA.
)

pause

