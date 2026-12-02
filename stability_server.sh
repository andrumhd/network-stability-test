#!/usr/bin/env bash
set -u -o pipefail
export LC_ALL=C
command -v iperf3 >/dev/null || { echo 'Install iperf3 first.'; exit 1; }
read -r -p 'Test name: ' name
[[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || { echo 'Invalid test name.'; exit 1; }
mkdir -p "$HOME/iperf3_logs" || exit 1
dir="$HOME/iperf3_logs/$(date -u +%F)_$name"
mkdir "$dir" || { echo 'Cannot create test folder (already exists or permission denied).'; exit 1; }
echo "Logging to $dir/server.log; stop with Ctrl+C after the client finishes."
iperf3 -s -p 5201 -i 1 --forceflush 2>&1 | while IFS= read -r line; do printf '%s | %s\n' "$(date -u '+%FT%T.%3NZ')" "$line"; done | tee "$dir/server.log"
