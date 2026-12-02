#!/bin/sh
# Builds the Windows .NET editor (default), the Windows export templates, or both.
#
#   ./build_windows.sh              editor + .NET glue + .NET assemblies/NuGet packages
#   ./build_windows.sh templates    debug + release export templates, installed for the editor
#   ./build_windows.sh all          both
#
# Linux and macOS templates come from the "Build Engine & Export Templates" GitHub
# workflow; install them with ./install_templates.sh <artifacts-dir>.
set -e

cd "$(dirname "$0")"
WHAT="${1:-editor}"

# Needs Visual Studio 2026 Build Tools (MSVC 14.50+) and SCons 4.10.1+: Godot
# 4.8's prebuilt ANGLE libraries are compiled with MSVC 14.50 and don't link with
# Visual Studio 2022. (With only VS 2022, add angle=no below.) Also the .NET 10 SDK.
#
# Godot looks for its Windows build dependencies (AccessKit, Direct3D 12 SDK) in
# %LOCALAPPDATA%\Godot\build_deps only when MSYSTEM is unset, and Git Bash always
# sets it. Pass the paths explicitly so this works from any shell.
# Install or update the dependencies from PowerShell or cmd (not Git Bash):
#   python misc\scripts\install_accesskit.py
#   python misc\scripts\install_d3d12_sdk_windows.py
#   python misc\scripts\install_angle.py
DEPS="${GODOT_BUILD_DEPS:-$LOCALAPPDATA\\Godot\\build_deps}"
set -- platform=windows module_mono_enabled=yes \
	"accesskit_sdk_path=$DEPS\\accesskit" \
	"mesa_libs=$DEPS\\mesa" \
	"agility_sdk_path=$DEPS\\agility_sdk" \
	"pix_path=$DEPS\\pix" \
	"angle_libs=$DEPS\\angle"

build_editor() {
	echo "==> Building Godot editor (scons)..."
	scons "$@" target=editor

	echo "==> Generating .NET glue..."
	bin/godot.windows.editor.x86_64.mono.exe --headless --generate-mono-glue modules/mono/glue

	echo "==> Building .NET assemblies and NuGet packages..."
	python modules/mono/build_scripts/build_assemblies.py --godot-output-dir bin --godot-platform=windows

	echo "==> Done: bin/godot.windows.editor.x86_64.mono.exe"
}

build_templates() {
	echo "==> Building Windows export templates (scons)..."
	scons "$@" target=template_debug
	scons "$@" target=template_release
	./install_templates.sh bin
}

case "$WHAT" in
	editor) build_editor "$@" ;;
	templates) build_templates "$@" ;;
	all) build_editor "$@"; build_templates "$@" ;;
	*) echo "usage: $0 [editor|templates|all]" >&2; exit 2 ;;
esac
