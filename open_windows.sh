#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="${1:-$(dirname "$SCRIPT_DIR")/counterclaim}"

"$SCRIPT_DIR/bin/godot.windows.editor.x86_64.mono.exe" --path "$PROJECT_DIR" --editor
