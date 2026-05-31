@echo off
setlocal
cd /d "%~dp0"

echo ==> Building Godot (scons)...
scons platform=windows target=editor module_mono_enabled=yes || exit /b 1

echo ==> Generating .NET glue...
bin\godot.windows.editor.x86_64.mono.exe --generate-mono-glue modules/mono/glue --headless || exit /b 1

echo ==> Building .NET assemblies...
python modules/mono/build_scripts/build_assemblies.py --godot-output-dir bin || exit /b 1

echo ==> Done: bin\godot.windows.editor.x86_64.mono.exe
