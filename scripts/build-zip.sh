#!/usr/bin/env bash
# Builds dist/outcome-writer.zip for Claude chat and the desktop app (Settings > Capabilities > Skills).
set -euo pipefail
cd "$(dirname "$0")/.."
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
cp -R plugins/outcome-writer/skills/outcome-writer "$stage/outcome-writer"
cp THIRD-PARTY-NOTICES.md "$stage/outcome-writer/"
mkdir -p dist
rm -f dist/outcome-writer.zip
(cd "$stage" && zip -qr "$OLDPWD/dist/outcome-writer.zip" outcome-writer)
unzip -l dist/outcome-writer.zip
