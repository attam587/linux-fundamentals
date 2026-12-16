# 🐧 Linux Fundamentals & 30-Day Bash Challenge

Hands-on Linux and shell scripting practice on the way to Platform / DevOps engineering.
One small, practical script per day, each with its own README explaining what it does and what I learned.

## 📁 Repository layout

```
.
├── 30-days/                 # Daily challenge, one folder per day
│   ├── day-01-system-info/
│   │   ├── README.md        # Task, usage, what I learned
│   │   └── system-info.sh
│   └── ...
├── script/                  # Earlier practice scripts
├── linux-boot-process.md    # Notes: how Linux boots
└── Network.txt              # Notes: networking basics
```

## ✅ Rules for every script

- Starts with `#!/usr/bin/env bash` and `set -euo pipefail`
- Has a `usage` / `--help` message
- Passes [`shellcheck`](https://www.shellcheck.net/)
- Has a README: **what it does · how to run it · what I learned**

## 🗓️ The plan

### Week 1: Basics
| Day | Script | Skills |
|---|---|---|
| 01 | [x] `system-info.sh`: hostname, OS, kernel, uptime, CPU, RAM, disk | command substitution, `uname`, `free`, `df` |
| 02 | [x] `disk-alert.sh`: warn when a mount is above X% | `df`, `awk`, conditionals |
| 03 | [x] `backup.sh`: tar a folder with timestamp, delete backups older than N days | `tar`, `date`, `find -mtime`, `trap` |
| 04 | [x] `log-search.sh`: search logs for a pattern, count by hour | `grep`, `sort`, `uniq -c` |
| 05 | [ ] `user-audit.sh`: list users, groups, sudoers, last logins | `/etc/passwd`, `getent`, `last` |
| 06 | [ ] `file-organizer.sh`: sort files into folders by extension | loops, parameter expansion |
| 07 | [ ] Week 1 review: refactor + improve READMEs | |

### Week 2: Scripting skills
| Day | Script | Skills |
|---|---|---|
| 08 | [ ] `args-demo.sh`: flags with `getopts` | `getopts`, `case` |
| 09 | [ ] `safe-run.sh`: error handling, `trap`, cleanup | `trap`, exit codes |
| 10 | [ ] `lib/log.sh`: reusable colored logging functions | functions, `source` |
| 11 | [ ] `config-loader.sh`: read settings from a `.env` file | config files, defaults |
| 12 | [ ] `retry.sh`: retry a command with backoff | loops, `sleep`, arithmetic |
| 13 | [ ] `csv-report.sh`: parse a CSV and print a summary | `awk`, `IFS`, `read` |
| 14 | [ ] Week 2 review | |

### Week 3: Ops tasks
| Day | Script | Skills |
|---|---|---|
| 15 | [ ] `service-check.sh`: check & restart a systemd service | `systemctl` |
| 16 | [ ] `port-check.sh`: which process uses a port, is a host reachable | `ss`, `nc`, `curl` |
| 17 | [ ] `http-health.sh`: check URLs, status codes, response time | `curl -w` |
| 18 | [ ] `log-rotate.sh`: compress & delete old logs | `gzip`, `find` |
| 19 | [ ] `cron-setup.sh`: install a cron job safely (idempotent) | `crontab` |
| 20 | [ ] `ssh-audit.sh`: check sshd config against a hardening list | `grep`, security |
| 21 | [ ] Week 3 review | |

### Week 4: DevOps flavor
| Day | Script | Skills |
|---|---|---|
| 22 | [ ] `docker-cleanup.sh`: remove dangling images, stopped containers | Docker CLI |
| 23 | [ ] `docker-healthcheck.sh`: report container status & restarts | `docker inspect`, `jq` |
| 24 | [ ] `k8s-pod-status.sh`: list failing / restarting pods | `kubectl`, `jq` |
| 25 | [ ] `k8s-logs.sh`: tail logs for all pods of a deployment | `kubectl` |
| 26 | [ ] `aws-inventory.sh`: list EC2, S3, EKS resources | AWS CLI, `--query` |
| 27 | [ ] `terraform-wrapper.sh`: fmt, validate, plan with checks | Terraform CLI |
| 28 | [ ] `git-repo-stats.sh`: commits per author, largest files | `git log` |
| 29 | [ ] `server-bootstrap.sh`: set up a fresh Ubuntu server | combining everything |
| 30 | [ ] GitHub Actions: run `shellcheck` on every push | CI/CD |

## 📈 Progress

**4 / 30 days completed**
