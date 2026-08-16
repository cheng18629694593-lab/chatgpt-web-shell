@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0push-to-github.ps1" -CommitMessage "Publish ChatGPT web shell"
pause

