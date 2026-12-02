@echo off
rem Builds the Windows .NET editor (default), the Windows export templates, or both.
rem
rem   build_windows.bat              editor + .NET glue + .NET assemblies/NuGet packages
rem   build_windows.bat templates    debug + release export templates, installed for the editor
rem   build_windows.bat all          both
rem
rem Needs Visual Studio 2026 Build Tools (MSVC 14.50+) and SCons 4.10.1+: Godot 4.8's
rem prebuilt ANGLE libraries don't link with Visual Studio 2022 (add angle=no to FLAGS
rem if you only have 2022). Also the .NET 10 SDK.
rem
rem Build dependencies are found in %LOCALAPPDATA%\Godot\build_deps. Install or update them with:
rem   python misc\scripts\install_accesskit.py
rem   python misc\scripts\install_d3d12_sdk_windows.py
rem   python misc\scripts\install_angle.py
setlocal
cd /d "%~dp0"

set WHAT=%~1
if "%WHAT%"=="" set WHAT=editor
set FLAGS=platform=windows module_mono_enabled=yes

if "%WHAT%"=="editor" goto editor
if "%WHAT%"=="all" goto editor
if "%WHAT%"=="templates" goto templates
echo usage: %~nx0 [editor^|templates^|all]
exit /b 2

:editor
echo ==^> Building Godot editor (scons)...
scons %FLAGS% target=editor || exit /b 1

echo ==^> Generating .NET glue...
bin\godot.windows.editor.x86_64.mono.exe --headless --generate-mono-glue modules\mono\glue || exit /b 1

echo ==^> Building .NET assemblies and NuGet packages...
python modules\mono\build_scripts\build_assemblies.py --godot-output-dir bin --godot-platform=windows || exit /b 1

echo ==^> Done: bin\godot.windows.editor.x86_64.mono.exe
if not "%WHAT%"=="all" exit /b 0

:templates
echo ==^> Building Windows export templates (scons)...
scons %FLAGS% target=template_debug || exit /b 1
scons %FLAGS% target=template_release || exit /b 1

rem install_templates.sh needs a POSIX shell (Git Bash).
sh install_templates.sh bin || exit /b 1
