#!/usr/bin/env bash
# disk-alert.sh - warn when a disk is fuller than a threshold
# Usage: ./disk-alert.sh [threshold]   (default: 80)
set -euo pipefail

THRESHOLD="${1:-80}"

# Make sure the threshold is a number
if ! [[ "$THRESHOLD" =~ ^[0-9]+$ ]]; then
  echo "Usage: $0 [threshold-percent]"
  exit 1
fi

echo "Checking disks (alert above ${THRESHOLD}%)..."
alert=0

while read -r filesystem size used avail percent mount; do
  usage="${percent%\%}"          # "45%" -> "45"
  if (( usage > THRESHOLD )); then
    echo "⚠️  $mount is ${usage}% full ($used used of $size)"
    alert=1
  else
    echo "✅ $mount is ${usage}% full"
  fi
done < <(df -P -h | grep '^/dev/')

exit "$alert"
