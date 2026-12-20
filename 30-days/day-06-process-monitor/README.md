# Day 06 – Process Monitor

A quick health check of the processes running on a Linux server:

- Process states: total, running, sleeping, stopped, zombie
- Load average compared to the number of CPU cores
- Top N processes by CPU and by memory
- Zombie processes with their parent PID
- Longest running processes (uptime in days/hours/minutes)
- Threshold check: warns about any process above the CPU or memory limit and exits with `1` (useful in cron or a CI health check)

## Usage

```bash
./process-monitor.sh                 # defaults: top 5, CPU 80%, MEM 80%
./process-monitor.sh -n 10           # show top 10
./process-monitor.sh -c 50 -m 30     # stricter limits
./process-monitor.sh -h              # help
```

Exit codes: `0` all OK, `1` a process is above a limit, `2` wrong usage.

Linux only (Ubuntu, Debian, RHEL, ...). On a Mac, try it in Docker:
`docker run --rm -it -v "$PWD":/w ubuntu bash /w/process-monitor.sh`

## What I learned

- `ps -eo` with custom columns, and `field=` to hide the header
- Process state codes: `R` running, `S`/`D` sleeping, `T` stopped, `Z` zombie
- What a zombie is: a finished child whose parent has not read its exit status yet
- `/proc/loadavg` and why load should be compared with `nproc`
- `etimes` gives process age in seconds, converted with awk math
- `getopts` for command-line options with validation
- Taking one `ps` snapshot so every section shows the same moment
- `head` + `set -o pipefail` can kill a script with exit 141 (SIGPIPE), so `awk 'NR <= n'` is safer
- Meaningful exit codes so other tools (cron, CI) can react
