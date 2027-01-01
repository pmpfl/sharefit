#!/bin/bash
# Everything the pull request checks run, on your own Mac.
# usage: scripts/check.sh [lint|test|security]   (no argument: all of them)
set -euo pipefail
cd "$(dirname "$0")/.."

minimum_coverage=95

lint() {
  swift format lint --strict --recursive Sources Tests Package.swift
  swiftlint lint --strict --quiet
  shellcheck install.sh scripts/*.sh
}

run_tests() {
  swift build -Xswiftc -warnings-as-errors
  swift test -Xswiftc -warnings-as-errors --enable-code-coverage
  local report
  report="$(swift test --show-codecov-path)"
  python3 - "$report" "$minimum_coverage" <<'PY'
import json, sys
files = [f for f in json.load(open(sys.argv[1]))["data"][0]["files"] if "/Sources/SharefitCore/" in f["filename"]]
covered = sum(f["summary"]["lines"]["covered"] for f in files)
total = sum(f["summary"]["lines"]["count"] for f in files)
if not total:
    sys.exit("no coverage data found for SharefitCore")
percent = 100 * covered / total
print(f"SharefitCore line coverage: {percent:.1f}% (minimum {sys.argv[2]}%)")
sys.exit(percent < float(sys.argv[2]))
PY
  smoke_test
}

# Runs the real program without touching the displays or your settings.
smoke_test() {
  local sharefit dir
  sharefit="$(swift build --show-bin-path)/sharefit"
  dir="$(mktemp -d)"
  export SHAREFIT_CONFIG="$dir/config.json"
  export LLVM_PROFILE_FILE=/dev/null # Do not leave coverage files in the project.
  grep -q macbook-pro-14 <<<"$("$sharefit" list)"
  "$sharefit" use macbook-pro-14 --no-retina
  python3 -c 'import json,sys; assert json.load(open(sys.argv[1])) == {"width": 1512, "height": 982, "retina": False}' "$SHAREFIT_CONFIG"
  if "$sharefit" use nonsense 2>/dev/null; then
    echo "a bad size was accepted" >&2
    exit 1
  fi
  rm -f "$SHAREFIT_CONFIG"
  rmdir "$dir"
  unset SHAREFIT_CONFIG LLVM_PROFILE_FILE
  echo "smoke test passed"
}

security() {
  gitleaks git . --no-banner --redact
  actionlint
  zizmor --offline --strict-collection .github
}

case "${1:-all}" in
  lint) lint ;;
  test) run_tests ;;
  security) security ;;
  all)
    lint & lint_job=$!
    security & security_job=$!
    failed=0
    scripts/check.sh test || failed=1
    wait "$lint_job" || { echo "lint failed" >&2; failed=1; }
    wait "$security_job" || { echo "security failed" >&2; failed=1; }
    [ "$failed" -eq 0 ] || exit 1
    echo "all checks passed"
    ;;
  *) echo "usage: scripts/check.sh [lint|test|security]" >&2; exit 2 ;;
esac
