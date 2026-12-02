#!/bin/sh
# Builds the macOS .NET editor and packs it into bin/Godot.app.
#
# Needs the .NET 10 SDK, and the AccessKit dependency installed once with:
#   python3 misc/scripts/install_accesskit.py
# (or build with accesskit=no). macOS export templates come from the
# "Build Engine & Export Templates" GitHub workflow; install them with
# ./install_templates.sh <artifacts-dir>.
set -e

cd "$(dirname "$0")"

echo "==> Building Godot (scons)..."
scons platform=macos target=editor module_mono_enabled=yes

echo "==> Generating .NET glue..."
bin/godot.macos.editor.arm64.mono --headless --generate-mono-glue modules/mono/glue

echo "==> Building .NET assemblies and NuGet packages..."
python3 modules/mono/build_scripts/build_assemblies.py --godot-output-dir bin --godot-platform=macos

echo "==> Packing .app bundle..."
rm -rf bin/Godot.app
cp -r misc/dist/macos_tools.app bin/Godot.app
mkdir -p bin/Godot.app/Contents/MacOS
cp bin/godot.macos.editor.arm64.mono bin/Godot.app/Contents/MacOS/Godot
cp -r bin/GodotSharp bin/Godot.app/Contents/Resources/

echo "==> Done: bin/Godot.app"
