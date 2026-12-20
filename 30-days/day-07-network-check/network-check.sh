#!/usr/bin/env bash
#
# Day 07 – Network Check
# A quick network health check for a Linux server: interfaces, gateway,
# DNS servers, name resolution, TCP reachability with latency, and
# listening ports. Works without ping/ip/ss by falling back to /proc.
# Exits with 1 if any target cannot be resolved or reached.
#
# Usage: ./network-check.sh [-t timeout_seconds] [host:port ...]

set -euo pipefail

TIMEOUT=3
DEFAULT_TARGETS=("github.com:443" "google.com:443" "1.1.1.1:53")

usage() {
  echo "Usage: $0 [-t timeout_seconds] [host:port ...]"
  echo "  -t  seconds to wait for each TCP connection (default: $TIMEOUT)"
  echo "  host:port targets to test (default: ${DEFAULT_TARGETS[*]})"
  exit 2
}

while getopts ":t:h" opt; do
  case "$opt" in
    t) TIMEOUT="$OPTARG" ;;
    h) usage ;;
    \?) echo "Unknown option: -$OPTARG"; usage ;;
    :)  echo "Option -$OPTARG needs a value"; usage ;;
  esac
done
shift $((OPTIND - 1))

[[ "$TIMEOUT" =~ ^[0-9]+$ ]] || { echo "Error: timeout must be a whole number"; exit 2; }

if [[ $# -gt 0 ]]; then
  TARGETS=("$@")
else
  TARGETS=("${DEFAULT_TARGETS[@]}")
fi

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script reads /proc/net. Run it on Linux or in Docker."
  exit 2
fi

section() {
  echo
  echo "=== $1 ==="
}

has() { command -v "$1" >/dev/null 2>&1; }

# /proc/net/route stores IPs as little-endian hex: 0101A8C0 -> 192.168.1.1
hex_to_ip() {
  local h=$1
  printf "%d.%d.%d.%d" "0x${h:6:2}" "0x${h:4:2}" "0x${h:2:2}" "0x${h:0:2}"
}

echo "Network report for $(hostname) – $(date '+%Y-%m-%d %H:%M:%S')"

section "Interfaces"
if has ip; then
  ip -brief address
else
  # Interface names from /proc/net/dev, plus received/sent bytes
  awk -F'[: ]+' 'NR > 2 { printf "%-12s rx %12s bytes   tx %12s bytes\n", $2, $3, $11 }' /proc/net/dev
fi

section "Default gateway"
gw_found=0
while read -r iface dest gw _; do
  if [[ "$dest" == "00000000" ]]; then
    echo "$(hex_to_ip "$gw") via $iface"
    gw_found=1
  fi
done < <(tail -n +2 /proc/net/route)
[[ $gw_found -eq 1 ]] || echo "No default route found"

section "DNS servers (/etc/resolv.conf)"
if grep -q '^nameserver' /etc/resolv.conf 2>/dev/null; then
  awk '/^nameserver/ { print $2 }' /etc/resolv.conf
else
  echo "No nameserver configured"
fi

section "Resolve and connect (timeout ${TIMEOUT}s)"
printf "%-28s %-16s %-8s %s\n" TARGET IP STATUS TIME
failures=0

for target in "${TARGETS[@]}"; do
  host="${target%:*}"
  port="${target##*:}"

  if [[ "$host" == "$target" || ! "$port" =~ ^[0-9]+$ ]]; then
    printf "%-28s %-16s %-8s %s\n" "$target" "-" "BAD" "use host:port"
    failures=$((failures + 1))
    continue
  fi

  # getent uses the same resolver as other programs (/etc/hosts, then DNS).
  # "|| true" keeps set -e + pipefail from ending the script on a failed lookup.
  ip_addr=$(getent ahostsv4 "$host" 2>/dev/null | awk 'NR == 1 { print $1 }' || true)
  if [[ -z "$ip_addr" ]]; then
    printf "%-28s %-16s %-8s %s\n" "$target" "-" "NO DNS" "-"
    failures=$((failures + 1))
    continue
  fi

  # Bash can open TCP connections itself through /dev/tcp/host/port
  start=$(date +%s%N)
  if timeout "$TIMEOUT" bash -c "exec 3<>/dev/tcp/$ip_addr/$port" 2>/dev/null; then
    ms=$(( ($(date +%s%N) - start) / 1000000 ))
    printf "%-28s %-16s %-8s %s\n" "$target" "$ip_addr" "OK" "${ms} ms"
  else
    printf "%-28s %-16s %-8s %s\n" "$target" "$ip_addr" "FAIL" "-"
    failures=$((failures + 1))
  fi
done

section "Listening TCP ports"
if has ss; then
  ss -tlnH | awk '{ print $4 }' | sort -u
else
  # State 0A = LISTEN. Address is HEXIP:HEXPORT. tcp6 may not exist.
  files=()
  for f in /proc/net/tcp /proc/net/tcp6; do [[ -r "$f" ]] && files+=("$f"); done
  ports=$(awk 'FNR > 1 && $4 == "0A" { split($2, a, ":"); print a[2] }' "${files[@]}" | sort -u)
  if [[ -z "$ports" ]]; then
    echo "None"
  else
    for p in $ports; do echo "port $((16#$p))"; done | sort -t' ' -k2 -n
  fi
fi

echo
if [[ $failures -eq 0 ]]; then
  echo "Result: all ${#TARGETS[@]} targets OK"
  exit 0
else
  echo "Result: $failures of ${#TARGETS[@]} targets failed"
  exit 1
fi
