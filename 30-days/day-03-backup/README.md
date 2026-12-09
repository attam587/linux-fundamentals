# Day 03 – Backup with Rotation

Creates a timestamped `.tar.gz` backup of a folder and deletes backups older than N days.

## Usage
./backup.sh ~/projects                    # backup to ~/backups, keep 7 days
./backup.sh ~/projects /mnt/backups 14    # custom destination, keep 14 days

Result: `projects-20261209-073500.tar.gz`

Restore: `tar -xzf projects-20261209-073500.tar.gz -C /restore/path`

Run daily with cron:
0 2 * * * /path/to/backup.sh /home/atta/projects >> /var/log/backup.log 2>&1

## What I learned
- Functions in Bash (log, usage)
- Timestamps with date '+%Y%m%d-%H%M%S'
- Creating archives with tar -czf and -C (no full paths inside the archive)
- trap ... EXIT to clean up a half-written file if the script fails
- Writing to a .part file and mv at the end (the backup is never half-done)
- Finding old files with find -mtime +N
