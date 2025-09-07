# Lab 7 - Shell Scripting Ops Toolkit

## Project Structure
- `scripts/`
  - `common.sh` : common helper functions (log, die, require).
  - `fm_tool.sh` : file management (find, archive, delete, retention).
  - `proc_watch.sh` : process monitoring (CPU, memory, optional kill).
  - `backup.sh` : timestamped backups with verification and retention.
  - `log_parse.sh` : log parsing for nginx/syslog.

- `lab7-outputs/`
  - `archive-*.tgz` : archived log files.
  - `lab7-*.tgz` : backup archives.
  - `top-programs.txt`, `top-error-times.txt` : syslog parsing results.
  - `lab7.log` : consolidated log file.
  - `lab7-cron.txt` : exported cron jobs.

## Usage
```bash
./scripts/fm_tool.sh --dir ~/lab7/demo --pattern "*.log" --archive --retention 3
(sleep 60 &) 
./scripts/proc_watch.sh --name sleep --samples 3 --interval 1
./scripts/backup.sh --source ~/lab7 --dest ~/lab7-outputs --name lab7 --retention 3
./scripts/log_parse.sh --file /var/log/syslog --type syslog --out ~/lab7-outputs
