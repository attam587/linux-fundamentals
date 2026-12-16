# Day 05 – User Audit

A quick security overview of the users on a Linux server:

1. Human users (UID range from `/etc/login.defs`) with their home and shell
2. All accounts that can log in (real shell, not `nologin`)
3. Accounts with UID 0 (warns if anything besides root has it)
4. Admin users: members of `sudo` / `wheel` / `admin`, plus rules in `/etc/sudoers`
5. Accounts with an empty password
6. The last 10 logins

## Usage
./user-audit.sh          # basic view
sudo ./user-audit.sh     # also reads /etc/sudoers and /etc/shadow

Linux only (Ubuntu, Debian, RHEL, ...). On a Mac, try it in Docker:
docker run --rm -it -v "$PWD":/w ubuntu bash /w/user-audit.sh

## What I learned
- How /etc/passwd, /etc/group and /etc/shadow are structured (fields split by `:`)
- getent to read users and groups (also works with LDAP, not just local files)
- awk -F: to filter by a field, and awk -v to pass Bash variables into awk
- /etc/login.defs defines which UIDs count as normal users (UID_MIN / UID_MAX)
- Why a second UID 0 account or an empty password is a red flag
- sudo vs wheel: Debian/Ubuntu use `sudo`, RHEL/Fedora use `wheel`
- Small helper functions (section) to keep the output tidy
