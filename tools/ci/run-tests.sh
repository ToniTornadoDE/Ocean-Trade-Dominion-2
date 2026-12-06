#!/usr/bin/env bash
# Runs the gdUnit4 suite headless in the order ADR-0008 requires:
# import first (a fresh clone has no .godot/ class cache), then the tests.
#
# Usage: tools/ci/run-tests.sh [godot-binary]
#   godot-binary defaults to $GODOT, then .godot-sdk/Godot_v4.7.2-stable_linux.x86_64.
#
# Exit codes are gdUnit4's, passed through unchanged:
#   0 all passed | 100 a test failed | 101 orphan nodes | 105 parse error
#   1 runner script did not load (usually: import missing)
#   3 no test cases found -- set by this script: gdUnit4 exits 0 then, and an
#     empty run is not a pass (ADR-0008: exit 0 "with at least one test")
# Every non-zero value is a failure for CI (ADR-0008, section 1).
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
godot="${1:-${GODOT:-$root/.godot-sdk/Godot_v4.7.2-stable_linux.x86_64}}"

if [[ ! -x "$godot" ]]; then
  echo "Godot binary not found or not executable: $godot" >&2
  exit 2
fi

cd "$root"
"$godot" --headless --path . --import

# --remote-debug keeps a script error from stopping at an interactive debug>
# prompt; it prints two expected ERROR lines about port 127.0.0.1:0.
log="$(mktemp)"
trap 'rm -f "$log"' EXIT
set +e
"$godot" --headless --path . -s -d --remote-debug tcp://127.0.0.1:0 \
  res://addons/gdUnit4/bin/GdUnitCmdTool.gd -a res://tests --ignoreHeadlessMode \
  2>&1 | tee "$log"
code=${PIPESTATUS[0]}
set -e

if [[ "$code" -eq 0 ]] && grep -q 'No test cases found' "$log"; then
  echo "No test cases found: not a pass." >&2
  code=3
fi

echo "gdUnit4 exit code: $code"
exit "$code"
