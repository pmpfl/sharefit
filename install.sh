#!/bin/bash
# Builds sharefit and starts it now and at every login. No admin rights needed.
# usage: ./install.sh [macbook name or size] [--no-retina]
set -euo pipefail
cd "$(dirname "$0")"

label=io.github.pmpfl.sharefit
app_dir="$HOME/Library/Application Support/sharefit"
binary="$app_dir/sharefit"
plist="$HOME/Library/LaunchAgents/$label.plist"
log="$HOME/Library/Logs/sharefit.log"

[ "$(uname)" = Darwin ] || { echo "sharefit only works on macOS." >&2; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "Please run this without sudo." >&2; exit 1; }
xcrun --find swift >/dev/null 2>&1 || { echo "Install Apple's tools first: xcode-select --install" >&2; exit 1; }

swift build -c release
built="$(swift build -c release --show-bin-path)/sharefit"
# Check the size before touching anything that is already installed.
[ $# -eq 0 ] || "$built" use "$@"

launchctl bootout "gui/$UID/$label" 2>/dev/null || true
for _ in {1..20}; do
  launchctl print "gui/$UID/$label" >/dev/null 2>&1 || break
  sleep 0.2
done

mkdir -p "$app_dir" "$(dirname "$plist")" "$(dirname "$log")"
rm -f "$binary"
cp "$built" "$binary"

plutil -create xml1 "$plist"
plutil -insert Label -string "$label" "$plist"
plutil -insert ProgramArguments -array "$plist"
plutil -insert ProgramArguments.0 -string "$binary" "$plist"
plutil -insert ProgramArguments.1 -string run "$plist"
plutil -insert RunAtLoad -bool true "$plist"
plutil -insert KeepAlive -bool true "$plist"
plutil -insert ThrottleInterval -integer 10 "$plist"
plutil -insert LimitLoadToSessionType -string Aqua "$plist"
plutil -insert StandardOutPath -string "$log" "$plist"
plutil -insert StandardErrorPath -string "$log" "$plist"

launchctl bootstrap "gui/$UID" "$plist"
echo
echo "sharefit is installed and running."
"$binary" status
echo
echo "Change the size: \"$binary\" use macbook-pro-14"
echo "Log:             $log"
