#!/usr/bin/env bash
set -u -o pipefail
export LC_ALL=C
for cmd in iperf3 ping timeout tee date; do command -v "$cmd" >/dev/null || { echo "Missing command: $cmd"; exit 1; }; done
read -r -p 'Test name: ' name
read -r -p 'Server IPv4 address: ' server
[[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || { echo 'Invalid test name.'; exit 1; }
[[ $server =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || { echo 'Enter an IPv4 address.'; exit 1; }
IFS=. read -r -a octets <<< "$server"
for octet in "${octets[@]}"; do (( 10#$octet <= 255 )) || { echo 'Invalid IPv4 address.'; exit 1; }; done
mkdir -p "$HOME/iperf3_logs" || exit 1
dir="$HOME/iperf3_logs/$(date -u +%F)_$name"
mkdir "$dir" || { echo 'Cannot create test folder (already exists or permission denied).'; exit 1; }
summary="$dir/test_summary.log"
log() { printf '%s | %s\n' "$(date -u '+%FT%T.%3NZ')" "$*" | tee -a "$summary"; }
stamp() { while IFS= read -r line; do printf '%s | %s\n' "$(date -u '+%FT%T.%3NZ')" "$line"; done; }
# Linux monotonic uptime, unaffected by wall-clock corrections.
now() { local up rest; read -r up rest < /proc/uptime; echo "${up%%.*}"; }
ping_pid=''; phase_pid=''
cleanup() { [[ -z $phase_pid ]] || kill -TERM "$phase_pid" 2>/dev/null || :; [[ -z $ping_pid ]] || kill -INT "$ping_pid" 2>/dev/null || :; }
trap 'cleanup; log "Test interrupted"; exit 130' INT TERM
trap cleanup EXIT
log "Test=$name server=$server; UTC timestamps"
iperf3 --version >> "$summary" 2>&1
ping -V >> "$summary" 2>&1
start=$(now)
ping -n -D -O -i 0.2 -w 86400 "$server" > "$dir/icmp.log" 2>&1 &
ping_pid=$!
log "ICMP started; PID=$ping_pid"
run_phase() {
  local index=$1 label=$2; shift 2
  local boundary=$((start + index * 21600)) end=$((start + (index+1)*21600)) remaining rc
  remaining=$((boundary - $(now)))
  if (( remaining > 0 )); then sleep "$remaining"; fi
  remaining=$((end - $(now)))
  if (( remaining <= 0 )); then log "$label skipped: phase window expired"; return; fi
  log "$label started; scheduled window remaining=${remaining}s"
  # Wall-clock guard includes connection setup; no automatic reconnect.
  timeout --signal=INT --kill-after=2s "${remaining}s" iperf3 -c "$server" -p 5201 -t "$remaining" -i 1 --forceflush "$@" > >(stamp > "$dir/client_${label}.log") 2>&1 &
  phase_pid=$!
  wait "$phase_pid"; rc=$?; phase_pid=''
  log "$label ended; exit=$rc; elapsed=$(( $(now)-start ))s"
  if (( rc == 124 || rc == 137 )); then log "$label reached external phase deadline (inspect final intervals for completion)"; fi
}
run_phase 0 UL_limited -b 12M
run_phase 1 UL_unlimited -b 0
run_phase 2 DL_limited -R -b 12M
run_phase 3 DL_unlimited -R -b 0
remaining=$((start+86400-$(now)))
if (( remaining > 0 )); then sleep "$remaining"; fi
wait "$ping_pid"; rc=$?; ping_pid=''
log "ICMP exit=$rc; test ended; elapsed=$(( $(now)-start ))s"
