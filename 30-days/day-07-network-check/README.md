# Day 07 – Network Check

A quick network health check for a Linux server:

- Interfaces with received/sent bytes (or `ip -brief address` if available)
- Default gateway, read from `/proc/net/route`
- DNS servers from `/etc/resolv.conf`
- Name resolution for each target (`getent`)
- TCP connection test with latency in ms, using Bash's built-in `/dev/tcp`
- Listening TCP ports (`ss`, or `/proc/net/tcp` when `ss` is not installed)
- Exits with `1` if any target cannot be resolved or reached (cron/CI friendly)

No `ping`, `ip`, `ss`, `curl` or `nc` needed, so it also runs in a bare `ubuntu` container.

## Usage

```bash
./network-check.sh                              # default targets
./network-check.sh github.com:443 db.local:5432 # your own host:port targets
./network-check.sh -t 1 example.com:80          # 1 second timeout
./network-check.sh -h                           # help
```

Exit codes: `0` all OK, `1` at least one target failed, `2` wrong usage.

Linux only. On a Mac, try it in Docker:
`docker run --rm -it -v "$PWD":/w ubuntu bash /w/network-check.sh`

## What I learned

- Bash can open TCP connections itself: `exec 3<>/dev/tcp/host/port`
- `timeout` stops a command that hangs (like a connection to a closed firewall port)
- `getent ahostsv4` resolves names the same way other programs do (`/etc/hosts`, then DNS)
- `/proc/net/route` stores IPs as little-endian hex (`0101A8C0` = `192.168.1.1`)
- In `/proc/net/tcp`, state `0A` means LISTEN and ports are hex (`$((16#1F90))` = 8080)
- `date +%s%N` gives nanoseconds, used to measure connection time
- `set -e` + `pipefail` ends the script when a command in a pipe fails (like a failed DNS lookup), so `|| true` is needed where failure is expected
- Checking with `command -v` whether a tool exists and falling back when it doesn't
- `${target%:*}` and `${target##*:}` to split `host:port` without `cut`
