#!/usr/bin/env bash
# system-info.sh - print a short report about this machine
set -euo pipefail

echo "===== System Info: $(date) ====="
echo "Hostname : $(hostname)"
echo "Kernel   : $(uname -r)"
echo "Uptime   : $(uptime)"
echo "CPU cores: $(getconf _NPROCESSORS_ONLN)"
echo ""
echo "Disk usage of / :"
df -h /
