
#!/usr/bin/env bash
set -u -o pipefail
export LC_ALL=C

# Test configuration
PHASE_DURATION=21600
TOTAL_DURATION=$((4 * PHASE_DURATION))
GRACE_PERIOD=10
TCP_INTERVAL=1
ICMP_INTERVAL=0.2
LIMITED_BITRATE=12M
PORT=5201

for cmd in iperf3 ping timeout tee date; do
  command -v "$cmd" >/dev/null || {
    echo "Missing command: $cmd"
    exit 1
  }
done

read -r -p 'Test name: ' name
read -r -p 'Server IPv4 address: ' server

[[ $name =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || {
  echo 'Invalid test name.'
  exit 1
}

[[ $server =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || {
  echo 'Enter an IPv4 address.'
  exit 1
}

IFS=. read -r -a octets <<< "$server"

for octet in "${octets[@]}"; do
  (( 10#$octet <= 255 )) || {
    echo 'Invalid IPv4 address.'
    exit 1
  }
done

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)" || exit 1
RESULTS_DIR="$SCRIPT_DIR/results"

mkdir -p "$RESULTS_DIR" || exit 1
dir="$RESULTS_DIR/$(date -u +%F)_$name"

mkdir "$dir" || {
  echo 'Cannot create test folder (already exists or permission denied).'
  exit 1
}

summary="$dir/test_summary.log"

log() {
  printf '%s | %s\n' "$(date -u '+%FT%T.%3NZ')" "$*" | tee -a "$summary"
}

stamp() {
  while IFS= read -r line; do
    printf '%s | %s\n' "$(date -u '+%FT%T.%3NZ')" "$line"
  done
}

# Linux monotonic uptime, unaffected by wall-clock corrections.
now() {
  local up rest
  read -r up rest < /proc/uptime
  echo "${up%%.*}"
}

ping_pid=''
phase_pid=''

cleanup() {
  [[ -z $phase_pid ]] || kill -TERM "$phase_pid" 2>/dev/null || :
  [[ -z $ping_pid ]] || kill -INT "$ping_pid" 2>/dev/null || :
}

trap 'cleanup; log "Test interrupted"; exit 130' INT TERM
trap cleanup EXIT

log "Test=$name server=$server; UTC timestamps"
log "Configuration: total=${TOTAL_DURATION}s phase=${PHASE_DURATION}s grace=${GRACE_PERIOD}s"
log "TCP interval=${TCP_INTERVAL}s ICMP interval=${ICMP_INTERVAL}s limited bitrate=$LIMITED_BITRATE"

iperf3 --version >> "$summary" 2>&1
ping -V >> "$summary" 2>&1

start=$(now)

# Continuous ICMP measurement
ping -n -D -O -i "$ICMP_INTERVAL" \
  -w "$TOTAL_DURATION" "$server" \
  > "$dir/icmp.log" 2>&1 &

ping_pid=$!
log "ICMP started; PID=$ping_pid"

run_phase() {
  local index=$1 label=$2
  shift 2

  local boundary=$((start + index * PHASE_DURATION))
  local end=$((start + (index + 1) * PHASE_DURATION))
  local remaining duration rc

  # Wait until the scheduled phase boundary.
  remaining=$((boundary - $(now)))

  if (( remaining > 0 )); then
    sleep "$remaining"
  fi

  remaining=$((end - $(now)))

  # Reserve time for graceful iperf3 termination.
  duration=$((remaining - GRACE_PERIOD))

  if (( duration <= 0 )); then
    log "$label skipped: insufficient time remaining"
    return
  fi

  log "$label started; scheduled window remaining=${remaining}s"
  log "$label TCP duration=${duration}s; reserved grace=${GRACE_PERIOD}s"

  # External timeout is a safety guard, not normal termination.
  # No automatic reconnect.
  timeout --signal=INT --kill-after=2s "${remaining}s" \
    iperf3 -c "$server" -p "$PORT" \
    -t "$duration" -i "$TCP_INTERVAL" \
    --forceflush "$@" \
    > >(stamp > "$dir/client_${label}.log") 2>&1 &

  phase_pid=$!

  wait "$phase_pid"
  rc=$?
  phase_pid=''

  log "$label ended; exit=$rc; elapsed=$(( $(now) - start ))s"

  case "$rc" in
    0)
      log "$label completed successfully"
      ;;
    124)
      log "$label exceeded safety timeout"
      ;;
    137)
      log "$label forcefully killed"
      ;;
    *)
      log "$label terminated unexpectedly; exit=$rc"
      ;;
  esac
}

# Phase 1: Limited uplink
run_phase 0 UL_limited -b "$LIMITED_BITRATE"

# Phase 2: Unlimited uplink
run_phase 1 UL_unlimited -b 0

# Phase 3: Limited downlink
run_phase 2 DL_limited -R -b "$LIMITED_BITRATE"

# Phase 4: Unlimited downlink
run_phase 3 DL_unlimited -R -b 0

# Preserve the full scheduled test duration.
remaining=$((start + TOTAL_DURATION - $(now)))

if (( remaining > 0 )); then
  sleep "$remaining"
fi

wait "$ping_pid"
rc=$?
ping_pid=''

log "ICMP exit=$rc; test ended; elapsed=$(( $(now) - start ))s"
