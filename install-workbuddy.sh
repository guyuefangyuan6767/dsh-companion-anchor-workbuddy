#!/usr/bin/env bash
set -euo pipefail
SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WB="${WORKBUDDY_CONFIG_DIR:-$HOME/.workbuddy}"
DEST="$WB/plugins/marketplaces/workbuddy-plugins-local/dsh-companion-anchor"

mkdir -p "$WB/rules" "$DEST"
cp -R "$SRC/.codebuddy-plugin" "$SRC/ai.workbuddy" "$SRC/rules" "$SRC/skills" "$DEST/"
cp "$SRC/README.md" "$DEST/README.md"
cp "$SRC/rules/anchor-wb.md" "$WB/rules/companion-anchor.md"

echo "[dsh-companion-anchor] installed to $DEST"
echo "[dsh-companion-anchor] alwaysApply rule: $WB/rules/companion-anchor.md"
echo "Restart WorkBuddy to activate. Run: node \"$DEST/skills/dsh-companion-anchor/scripts/anchor_wb.mjs\" selftest"
