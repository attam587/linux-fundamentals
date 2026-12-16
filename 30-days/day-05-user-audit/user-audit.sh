#!/usr/bin/env bash
# user-audit.sh - quick security overview of the users on a Linux machine
# Shows: human users, users with a login shell, sudo/admin users,
#        users with an empty password (needs sudo) and last logins.
# Usage: ./user-audit.sh          (run with sudo to see everything)
set -euo pipefail

if [[ "$(uname -s)" != "Linux" ]]; then
  echo "❌ This script is for Linux (it reads /etc/passwd with getent)."
  exit 1
fi

section() {
  echo
  echo "=== $* ==="
}

# --- 1. Human users: UID range comes from /etc/login.defs (default 1000-60000) ---
UID_MIN="$(awk '/^UID_MIN/ { print $2 }' /etc/login.defs 2>/dev/null || true)"
UID_MAX="$(awk '/^UID_MAX/ { print $2 }' /etc/login.defs 2>/dev/null || true)"
UID_MIN="${UID_MIN:-1000}"
UID_MAX="${UID_MAX:-60000}"

section "Human users (UID ${UID_MIN}-${UID_MAX})"
printf '  %-15s %-6s %-25s %s\n' "USER" "UID" "HOME" "SHELL"
getent passwd | awk -F: -v min="$UID_MIN" -v max="$UID_MAX" '$3 >= min && $3 <= max {
  printf "  %-15s %-6s %-25s %s\n", $1, $3, $6, $7
}'

# --- 2. Every account that can log in (has a real shell) ---
section "Accounts with a login shell"
getent passwd | awk -F: '$7 !~ /(nologin|false|sync|shutdown|halt)$/ { print "  " $1 " (" $7 ")" }'

# --- 3. Accounts with UID 0 (should only be root!) ---
section "Accounts with UID 0"
getent passwd | awk -F: '$3 == 0 { print "  " $1 }'
uid0_count="$(getent passwd | awk -F: '$3 == 0' | wc -l)"
(( uid0_count > 1 )) && echo "  ⚠️  More than one account has UID 0!"

# --- 4. Admin users: members of sudo / wheel / admin groups ---
section "Admin users (sudo / wheel / admin groups)"
found=0
for group in sudo wheel admin; do
  if line="$(getent group "$group")"; then
    members="$(cut -d: -f4 <<< "$line")"
    echo "  $group: ${members:-(no members)}"
    found=1
  fi
done
(( found == 0 )) && echo "  No sudo/wheel/admin group found"

# Extra sudo rules in /etc/sudoers and /etc/sudoers.d (needs root)
if [[ -r /etc/sudoers ]]; then
  echo "  Rules in sudoers files:"
  grep -hEv '^\s*(#|$|Defaults)' /etc/sudoers /etc/sudoers.d/* 2>/dev/null | sed 's/^/    /' || true
else
  echo "  (run with sudo to also read /etc/sudoers)"
fi

# --- 5. Accounts with an empty password (needs root) ---
section "Accounts with an empty password"
if [[ -r /etc/shadow ]]; then
  empty="$(awk -F: '$2 == "" { print "  ⚠️  " $1 }' /etc/shadow)"
  echo "${empty:-  ✅ none}"
else
  echo "  (run with sudo to check /etc/shadow)"
fi

# --- 6. Last logins ---
section "Last 10 logins"
if command -v last >/dev/null && last -n 10 >/dev/null 2>&1; then
  last -n 10 | grep -v '^$' | sed 's/^/  /'
else
  echo "  'last' not available (no login history on this system)"
fi
