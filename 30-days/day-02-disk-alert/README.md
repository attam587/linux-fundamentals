# Day 02 – Disk Usage Alert

Warns when any disk is fuller than a threshold (default 80%).

## Usage
./disk-alert.sh        # alert above 80%
./disk-alert.sh 90     # alert above 90%

Exit code: 0 = all OK, 1 = at least one disk above threshold.

## What I learned
- Default arguments with ${1:-80}
- Reading command output line by line with while read
- Removing text with ${var%pattern}
- Number comparison with (( ))
- Exit codes so other tools (cron, monitoring) can react
