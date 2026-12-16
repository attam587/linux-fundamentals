# Day 04 – Log Search

Searches a log file for a pattern (case-insensitive) and shows how many matches there were per hour, plus the last 5 matching lines.

## Usage
./log-search.sh "Failed password" sample.log     # try it with the sample log
sudo ./log-search.sh "Failed password" /var/log/auth.log
./log-search.sh error /var/log/syslog.2.gz        # gzipped logs work too

## Example output
🔎 'Failed password' in sample.log: 6 match(es)

Matches per hour:
  Dec 16 08:00         2  ##
  Dec 16 09:00         3  ###
  Dec 16 10:00         1  #

Exit code: 0 = ran fine (with or without matches), 1 = bad usage or unreadable file.

## What I learned
- grep -i for case-insensitive search, and `--` so patterns starting with "-" still work
- zcat -f to read plain and .gz files the same way
- awk to cut out fields (date + hour) from each line, for two different timestamp formats
- Counting with sort | uniq -c
- Here-strings (<<< "$var") to feed a variable into a command
- printf for aligned columns and a small text bar chart
