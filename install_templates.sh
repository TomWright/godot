#!/bin/sh
# Installs export templates into the editor's standard templates folder
# (e.g. %APPDATA%\Godot\export_templates\4.8.rc.mono), so export presets
# need no custom template paths.
#
#   ./install_templates.sh <dir> [<dir>...]
#
# Each <dir> is searched recursively for template binaries built by scons
# (bin/) or downloaded from the "Build Engine & Export Templates" workflow
# (unzip the artifacts first):
#   godot.windows.template_{debug,release}.x86_64.mono[.console].exe (+ D3D12 DLLs)
#   godot.linuxbsd.template_{debug,release}.x86_64.mono
#   godot.macos.template_{debug,release}.universal.mono
#
# Set GODOT_TEMPLATES_DIR to install somewhere else.
set -e

cd "$(dirname "$0")"
[ $# -gt 0 ] || { echo "usage: $0 <dir> [<dir>...]" >&2; exit 2; }

PY="$(command -v python3 || command -v python)"

# Same rule as GODOT_VERSION_FULL_CONFIG: <major>.<minor>[.<patch>].<status>.mono
VERSION="$("$PY" -c "
import os, version as v
n = f'{v.major}.{v.minor}' + (f'.{v.patch}' if v.patch else '')
print(f\"{n}.{os.environ.get('GODOT_VERSION_STATUS', v.status)}.mono\")
")"

case "$(uname -s)" in
	MINGW* | MSYS* | CYGWIN*) BASE="$(cygpath -u "$APPDATA")/Godot" ;;
	Darwin) BASE="$HOME/Library/Application Support/Godot" ;;
	*) BASE="${XDG_DATA_HOME:-$HOME/.local/share}/godot" ;;
esac
DEST="${GODOT_TEMPLATES_DIR:-$BASE/export_templates/$VERSION}"
mkdir -p "$DEST"
echo "==> Installing export templates for $VERSION into $DEST"

LIST="$(mktemp)"
trap 'rm -f "$LIST"' EXIT
find "$@" -type f \( -name 'godot.*.template_*' -o -name 'D3D12Core.dll' -o -name 'd3d12SDKLayers.dll' \) > "$LIST"

MAC_DEBUG=""
MAC_RELEASE=""
while IFS= read -r f; do
	case "$(basename "$f")" in
		godot.windows.template_debug.x86_64.mono.exe) n=windows_debug_x86_64.exe ;;
		godot.windows.template_debug.x86_64.mono.console.exe) n=windows_debug_x86_64_console.exe ;;
		godot.windows.template_release.x86_64.mono.exe) n=windows_release_x86_64.exe ;;
		godot.windows.template_release.x86_64.mono.console.exe) n=windows_release_x86_64_console.exe ;;
		# The Windows exporter copies these next to the game when it finds them here.
		D3D12Core.dll) n=D3D12Core.x86_64.dll ;;
		d3d12SDKLayers.dll) n=d3d12SDKLayers.x86_64.dll ;;
		godot.linuxbsd.template_debug.x86_64.mono) n=linux_debug.x86_64 ;;
		godot.linuxbsd.template_release.x86_64.mono) n=linux_release.x86_64 ;;
		godot.macos.template_debug.universal.mono) MAC_DEBUG="$f"; continue ;;
		godot.macos.template_release.universal.mono) MAC_RELEASE="$f"; continue ;;
		*) continue ;;
	esac
	cp "$f" "$DEST/$n"
	chmod +x "$DEST/$n" 2>/dev/null || true
	echo "  $n"
done < "$LIST"

# macOS templates ship as macos.zip containing an app bundle.
if [ -n "$MAC_DEBUG$MAC_RELEASE" ]; then
	"$PY" - "$DEST/macos.zip" "$MAC_DEBUG" "$MAC_RELEASE" <<'EOF'
import os, sys, zipfile
out, dbg, rel = sys.argv[1:4]
src = os.path.join("misc", "dist", "macos_template.app")
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for root, _, files in os.walk(src):
        for f in files:
            p = os.path.join(root, f)
            z.write(p, "macos_template.app/" + os.path.relpath(p, src).replace(os.sep, "/"))
    for path, name in ((dbg, "godot_macos_debug.universal"), (rel, "godot_macos_release.universal")):
        if path:
            info = zipfile.ZipInfo("macos_template.app/Contents/MacOS/" + name)
            info.external_attr = 0o100755 << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            with open(path, "rb") as fh:
                z.writestr(info, fh.read())
EOF
	echo "  macos.zip"
fi

echo "$VERSION" > "$DEST/version.txt"
echo "==> Done"
