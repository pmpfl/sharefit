#!/bin/bash
# Stops sharefit and removes everything it installed. Your displays go back to normal.
set -euo pipefail

label=io.github.pmpfl.sharefit
launchctl bootout "gui/$UID/$label" 2>/dev/null || true
rm -f "$HOME/Library/LaunchAgents/$label.plist" \
  "$HOME/Library/Logs/sharefit.log" \
  "$HOME/Library/Application Support/sharefit/sharefit" \
  "$HOME/Library/Application Support/sharefit/config.json"
rmdir "$HOME/Library/Application Support/sharefit" 2>/dev/null || true
echo "sharefit is removed."
