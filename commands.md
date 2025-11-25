# Quick reference

## Overview
- `find`: searches the filesystem by walking directories and applying tests (very flexible, real-time).
- `locate`: searches a filename database (fast but depends on an up-to-date DB created by `updatedb`).
- `which`: shows the path of an executable found in your `PATH` (shell-specific; use `command -v` for POSIX-compliant behavior).

---

## find
Usage:
```bash
find <path> <tests/actions>
```
Common examples:
```bash
find . -name '*.php' -type f
find /var -mtime -7 -type f            # files modified in last 7 days
find / -type f -size +10M              # files larger than 10 MB
find . -name 'config.php' -exec ls -l {} \;
```
Notes:
- Powerful predicates: `-name`, `-type`, `-mtime`, `-size`, `-user`, `-perm`, etc.
- Use `-maxdepth` / `-mindepth` to limit recursion.
- Runs on live filesystem (no DB).

---

## locate
Usage:
```bash
locate <pattern>
```
Examples:
```bash
locate README.md
locate -i bashrc       # case-insensitive search
locate -r '\.conf$'    # regex search
```
Notes:
- Very fast because it queries a database (usually mlocate or plocate).
- Update the DB with `sudo updatedb` (often run periodically by the system).
- May return stale results until DB is updated.

---

## which (and alternatives)
Usage:
```bash
which <command>
```
Example:
```bash
which python3
```
Notes and alternatives:
- `which` prints the path of the executable that would run (depends on PATH).
- It may not report shell builtins or aliases. Prefer:
    - `command -v <name>` (POSIX, reliable for functions/builtins)
    - `type -a <name>` (shows all matches including aliases, functions, builtins, files)

---

## Quick comparison
- find: full filesystem search, flexible but slower.
- locate: DB-backed, very fast, may be outdated.
- which: shows executable in PATH; use `command -v`/`type -a` for more accurate shell-aware results.

--- 
Tip: combine tools — use `locate` for quick hits, then `find` when you need live or content-based searches (or to run actions on results).

## crontab
Typing `crontab -e` opens the crontab editor to create or edit scheduled jobs. Each non-comment line contains six fields:
```
<minute> <hour> <day-of-month> <month> <day-of-week> <command>
```
Example:
```cron
0 2 * * * /usr/bin/backup.sh   # runs daily at 02:00
@reboot /usr/bin/start-daemon   # special @-style entry
```
Notes:
- Use `#` for comments and blank lines for separation.
- Special strings: `@reboot`, `@daily`, `@hourly`, `@weekly`, `@monthly`, `@yearly`.
- Environment variables (e.g., `PATH`) can be set at top of the file.

## at
The `at` utility schedules one-time, non-interactive jobs.
Examples:
```bash
echo "tar -czf /tmp/home.tgz /home/user" | at 22:00
at 5pm -f myscript.sh
```
Useful commands:
- `atq` — list pending jobs
- `atrm <job>` — remove a job
Notes:
- `at` jobs run once at the specified time; they do not persist across reboots unless re-scheduled.
- Ensure `atd`/`atrun` daemon is running on the system.

## nice / renice
`nice` adjusts a process's scheduling priority when starting it; `renice` changes the priority of running processes.
- Niceness range: -20 (highest priority) to 19 (lowest priority).
- Higher nice value → lower CPU priority; lower (negative) value → higher priority (requires root).
Examples:
```bash
nice -n 10 ./long-running-task   # start with lower priority
sudo renice -5 -p 12345          # increase priority of PID 12345
```

## load average
View system load with `w`, `top`, or `uptime`. The load average shows the average number of runnable or uninterruptible processes over 1, 5, and 15 minutes:
```
load average: 0.85, 0.60, 0.40
```
Interpretation:
- Compare the load numbers to the count of CPU cores. A load of ~1.0 per core generally means full utilization.
- Short spikes are normal; sustained high load indicates CPU or I/O contention that may require investigation.
- Use `top`/`htop` to identify which processes contribute to load and whether the bottleneck is CPU, I/O, or something else.
