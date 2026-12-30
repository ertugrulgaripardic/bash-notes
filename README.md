# bash-notes

Bash scripting notes and small operations scripts. The scripts are tested and meant to be read as examples of safe defaults.

## Contents

| File | What it does |
|---|---|
| [disk_check.sh](disk_check.sh) | Warns when a filesystem is fuller than a threshold (exit code 1 if so) |
| [log_error_count.sh](log_error_count.sh) | Counts matching log lines per hour and shows the busiest hours |

## Start every script like this

~~~bash
#!/usr/bin/env bash
set -euo pipefail
~~~

- `-e`: stop on the first command that fails
- `-u`: treat unset variables as errors (catches typos)
- `-o pipefail`: a pipeline fails if any command in it fails, not only the last one

## Variables and quoting

~~~bash
name="web 01"
echo "$name"                 # always quote variables; without quotes this splits into two words
echo "${var:-default}"       # use a default if unset or empty
echo "${file%.log}"          # strip a suffix
echo "${file##*/}"           # strip the directory (like basename)
files=(a.txt b.txt)          # arrays
echo "${files[@]}"           # all elements, each one quoted properly
~~~

## Conditions

~~~bash
if [[ -f "$file" ]]; then ... fi          # regular file exists
[[ -d "$dir" ]]  [[ -r "$file" ]]  [[ -z "$var" ]]  [[ -n "$var" ]]
[[ "$a" == "$b" ]]   [[ "$n" -gt 5 ]]   (( n > 5 ))
command -v kubectl >/dev/null || { echo "kubectl not found" >&2; exit 1; }
~~~

## Loops

~~~bash
for host in web1 web2 web3; do
    ssh "$host" uptime
done

while IFS= read -r line; do
    echo "line: $line"
done < input.txt

for f in /var/log/app/*.log; do
    [[ -e "$f" ]] || continue            # the glob may match nothing
    gzip "$f"
done
~~~

## Functions, exit codes and cleanup

~~~bash
log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >&2; }

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT                  # runs on any exit, even after an error

some_command || { log "some_command failed"; exit 1; }
echo "last exit code: $?"
~~~

## Text processing

~~~bash
grep -E "ERROR|FATAL" app.log | wc -l
awk -F',' '{sum += $3} END {print sum}' data.csv
sed -n '10,20p' file.txt                  # print lines 10 to 20
sort | uniq -c | sort -nr | head          # frequency count
xargs -P 4 -I{} curl -s {}                # run 4 in parallel
~~~

## Habits

- Quote variables. Use `[[ ]]` instead of `[ ]`.
- Check inputs and print a usage message when arguments are missing.
- Return meaningful exit codes (0 = ok, non-zero = problem) so cron and monitoring can react.
- Print errors to stderr (`>&2`).
- Run `shellcheck script.sh` if it is installed; it catches most common mistakes.
- Test destructive commands with `echo` in front first: `echo rm -rf "$dir"`.
