#!/usr/bin/env bash
set -u -o pipefail
export LC_ALL=C
command -v iperf3 >/dev/null || { echo 'Install iperf3 first.'; exit 1; }
read -r -p 'Test name: ' name
[[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || { echo 'Invalid test name.'; exit 1; }

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
RESULTS_DIR="$SCRIPT_DIR/results"

mkdir -p "$RESULTS_DIR" || exit 1
dir="$RESULTS_DIR/$(date -u +%F)_$name"

mkdir "$dir" || { echo 'Cannot create test folder (already exists or permission denied).'; exit 1; }
echo "Logging to $dir/server.log; stop with Ctrl+C after the client finishes."
iperf3 -s -p 5201 -i 1 --forceflush 2>&1 | while IFS= read -r line; do printf '%s | %s\n' "$(date -u '+%FT%T.%3NZ')" "$line"; done | tee "$dir/server.log"
