@echo off
setlocal
set SCRIPT_DIR=%~dp0
if "%~1"=="" (
    set PROJECT_DIR=%SCRIPT_DIR%..\counterclaim
) else (
    set PROJECT_DIR=%~1
)

start "" "%SCRIPT_DIR%bin\godot.windows.editor.x86_64.mono.exe" --path "%PROJECT_DIR%" --editor
