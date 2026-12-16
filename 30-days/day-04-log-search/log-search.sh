#!/usr/bin/env bash
# log-search.sh - search a log file for a pattern and count matches per hour
# Usage: ./log-search.sh <pattern> [logfile]   (default: /var/log/syslog)
# Works with classic syslog lines ("Dec 16 19:27:01 host ...")
# and ISO timestamps ("2026-12-16T19:27:01+01:00 host ..."). .gz files work too.
set -euo pipefail

PATTERN="${1:-}"
LOGFILE="${2:-/var/log/syslog}"

if [[ -z "$PATTERN" ]]; then
  echo "Usage: $0 <pattern> [logfile]"
  exit 1
fi

if [[ ! -r "$LOGFILE" ]]; then
  echo "❌ Cannot read '$LOGFILE' (missing, or try sudo)"
  exit 1
fi

# zcat -f reads normal AND gzipped files
matches="$(zcat -f "$LOGFILE" | grep -i -- "$PATTERN" || true)"

if [[ -z "$matches" ]]; then
  echo "No lines matching '$PATTERN' in $LOGFILE"
  exit 0
fi

total="$(wc -l <<< "$matches")"
echo "🔎 '$PATTERN' in $LOGFILE: $total match(es)"
echo
echo "Matches per hour:"

# Pull out "date hour" from each line, then count with sort | uniq -c
awk '
  $1 ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}T/ { print substr($1, 1, 10), substr($1, 12, 2) ":00"; next }  # ISO
  { split($3, t, ":"); print $1, $2, t[1] ":00" }                                                 # syslog
' <<< "$matches" | sort | uniq -c | while read -r count when; do
  bar="$(printf '%*s' "$(( count > 50 ? 50 : count ))" '' | tr ' ' '#')"
  printf '  %-16s %5d  %s\n' "$when" "$count" "$bar"
done

echo
echo "Last 5 matches:"
tail -n 5 <<< "$matches" | sed 's/^/  /'
