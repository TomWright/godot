#!/bin/sh
set -e

cd "$(dirname "$0")"

echo "==> Building Godot (scons)..."
scons platform=windows target=editor module_mono_enabled=yes

echo "==> Generating .NET glue..."
bin/godot.windows.editor.x86_64.mono.exe --generate-mono-glue modules/mono/glue --headless

echo "==> Building .NET assemblies..."
python3 modules/mono/build_scripts/build_assemblies.py --godot-output-dir bin

echo "==> Done: bin/godot.windows.editor.x86_64.mono.exe"
