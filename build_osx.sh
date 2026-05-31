#!/bin/sh
set -e

cd "$(dirname "$0")"

echo "==> Building Godot (scons)..."
scons platform=macos target=editor module_mono_enabled=yes

echo "==> Generating .NET glue..."
bin/godot.macos.editor.arm64.mono --generate-mono-glue modules/mono/glue --headless

echo "==> Building .NET assemblies..."
python3 modules/mono/build_scripts/build_assemblies.py --godot-output-dir bin

echo "==> Packing .app bundle..."
rm -rf bin/Godot.app
cp -r misc/dist/macos_tools.app bin/Godot.app
mkdir -p bin/Godot.app/Contents/MacOS
cp bin/godot.macos.editor.arm64.mono bin/Godot.app/Contents/MacOS/Godot
cp -r bin/GodotSharp bin/Godot.app/Contents/Resources/

echo "==> Done: bin/Godot.app"
