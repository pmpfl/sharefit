#!/bin/bash
# Downloads the latest sharefit, checks it, and sets it up for your user. No admin rights needed.
#   curl -fsSL https://raw.githubusercontent.com/pmpfl/sharefit/main/install.sh | bash
# Without the question:
#   curl -fsSL https://raw.githubusercontent.com/pmpfl/sharefit/main/install.sh | bash -s -- macbook-pro-14
set -euo pipefail

stop() {
  echo "sharefit: $1" >&2
  exit 1
}

# Everything is in a function, so a download that stops halfway runs nothing.
main() {
  local url="${SHAREFIT_DOWNLOAD:-https://github.com/pmpfl/sharefit/releases/latest/download}"
  [ "$(uname)" = Darwin ] || stop "this only works on a Mac"
  [ "$(id -u)" -ne 0 ] || stop "please run this without sudo"
  [ "$(sw_vers -productVersion | cut -d. -f1)" -ge 13 ] || stop "this needs macOS 13 or later"

  folder="$(mktemp -d)"
  trap 'rm -rf "$folder"' EXIT
  cd "$folder"
  echo "Downloading sharefit..."
  curl -fsSL --remote-name-all "$url/sharefit.zip" "$url/sharefit.zip.sha256" || stop "the download failed"
  shasum -a 256 --check --status sharefit.zip.sha256 || stop "the download is damaged, please try again"
  unzip -q sharefit.zip
  ./sharefit setup "$@"
}

main "$@"
