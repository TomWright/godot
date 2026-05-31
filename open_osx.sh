#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="${1:-$(dirname "$SCRIPT_DIR")/counterclaim}"

open "$SCRIPT_DIR/bin/Godot.app" --args --path "$PROJECT_DIR" --editor
