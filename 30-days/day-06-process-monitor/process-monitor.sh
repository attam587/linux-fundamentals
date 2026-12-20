#!/usr/bin/env bash
#
# Day 06 – Process Monitor
# Shows what is running on a Linux box: process states, top CPU and
# memory users, zombies, and long-running processes.
# Exits with 1 if any process is above the CPU/MEM threshold (cron/CI friendly).
#
# Usage: ./process-monitor.sh [-n top_count] [-c cpu_threshold] [-m mem_threshold]

set -euo pipefail

TOP=5
CPU_LIMIT=80
MEM_LIMIT=80

usage() {
  echo "Usage: $0 [-n top_count] [-c cpu_threshold] [-m mem_threshold]"
  echo "  -n  how many processes to show in each top list (default: $TOP)"
  echo "  -c  warn when a process uses more than this % CPU (default: $CPU_LIMIT)"
  echo "  -m  warn when a process uses more than this % MEM (default: $MEM_LIMIT)"
  exit 2
}

while getopts ":n:c:m:h" opt; do
  case "$opt" in
    n) TOP="$OPTARG" ;;
    c) CPU_LIMIT="$OPTARG" ;;
    m) MEM_LIMIT="$OPTARG" ;;
    h) usage ;;
    \?) echo "Unknown option: -$OPTARG"; usage ;;
    :)  echo "Option -$OPTARG needs a value"; usage ;;
  esac
done

for v in "$TOP" "$CPU_LIMIT" "$MEM_LIMIT"; do
  [[ "$v" =~ ^[0-9]+$ ]] || { echo "Error: '$v' is not a whole number"; exit 2; }
done

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "This script reads Linux ps fields (etimes). Run it on Linux or in Docker."
  exit 2
fi

section() {
  echo
  echo "=== $1 ==="
}

# One snapshot of all processes, so every section sees the same data.
# Trailing '=' removes the header line.
# Note: top lists use awk 'NR <= n' instead of head, because head closes the
# pipe early and with pipefail that ends the script with exit 141 (SIGPIPE).
SNAPSHOT="$(ps -eo pid=,ppid=,user=,stat=,pcpu=,pmem=,etimes=,comm=)"

echo "Process report for $(hostname) – $(date '+%Y-%m-%d %H:%M:%S')"

section "Process states"
echo "$SNAPSHOT" | awk '
  { total++; s = substr($4, 1, 1); count[s]++ }
  END {
    printf "Total:    %d\n", total
    printf "Running:  %d\n", count["R"]
    printf "Sleeping: %d\n", count["S"] + count["D"] + count["I"]
    printf "Stopped:  %d\n", count["T"]
    printf "Zombie:   %d\n", count["Z"]
  }'

section "Load average"
read -r l1 l5 l15 _ < /proc/loadavg
cores=$(nproc)
echo "1m: $l1   5m: $l5   15m: $l15   (CPU cores: $cores)"

section "Top $TOP by CPU"
printf "%-8s %-12s %6s %6s  %s\n" PID USER %CPU %MEM COMMAND
echo "$SNAPSHOT" | sort -k5 -nr |
  awk -v n="$TOP" 'NR <= n { printf "%-8s %-12s %6s %6s  %s\n", $1, $3, $5, $6, $8 }'

section "Top $TOP by memory"
printf "%-8s %-12s %6s %6s  %s\n" PID USER %CPU %MEM COMMAND
echo "$SNAPSHOT" | sort -k6 -nr |
  awk -v n="$TOP" 'NR <= n { printf "%-8s %-12s %6s %6s  %s\n", $1, $3, $5, $6, $8 }'

section "Zombie processes"
zombies=$(echo "$SNAPSHOT" | awk '$4 ~ /^Z/')
if [[ -z "$zombies" ]]; then
  echo "None"
else
  printf "%-8s %-8s %s\n" PID PPID COMMAND
  echo "$zombies" | awk '{ printf "%-8s %-8s %s\n", $1, $2, $8 }'
  echo "Tip: a zombie goes away when its parent (PPID) reaps it or exits."
fi

section "Longest running (top $TOP)"
printf "%-8s %-12s %-14s %s\n" PID USER UPTIME COMMAND
echo "$SNAPSHOT" | sort -k7 -nr |
  awk -v n="$TOP" 'NR <= n {
    t = $7; d = int(t / 86400); h = int((t % 86400) / 3600); m = int((t % 3600) / 60)
    printf "%-8s %-12s %-14s %s\n", $1, $3, sprintf("%dd %02dh %02dm", d, h, m), $8
  }'

section "Threshold check (CPU > ${CPU_LIMIT}% or MEM > ${MEM_LIMIT}%)"
alerts=$(echo "$SNAPSHOT" | awk -v cpu="$CPU_LIMIT" -v mem="$MEM_LIMIT" '
  $5 > cpu || $6 > mem { printf "WARNING: PID %s (%s) CPU %s%% MEM %s%%\n", $1, $8, $5, $6 }')

if [[ -z "$alerts" ]]; then
  echo "OK – no process above the limits"
  exit 0
else
  echo "$alerts"
  exit 1
fi
