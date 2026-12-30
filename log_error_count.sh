#!/usr/bin/env bash
# Count ERROR lines per hour in a log whose lines start with "YYYY-MM-DD HH:MM:SS".
# Usage: ./log_error_count.sh /var/log/app/app.log [pattern]   (pattern defaults to ERROR)
set -euo pipefail

if [[ $# -lt 1 ]]; then
    echo "usage: $0 <logfile> [pattern]" >&2
    exit 2
fi

logfile="$1"
pattern="${2:-ERROR}"

if [[ ! -r "$logfile" ]]; then
    echo "cannot read: $logfile" >&2
    exit 2
fi

# Keep the date and hour (first 13 characters), count, show busiest hours first
grep -F -- "$pattern" "$logfile" \
    | cut -c1-13 \
    | sort \
    | uniq -c \
    | sort -nr \
    | head -n 10 \
    | awk '{printf "%6d  %s:00\n", $1, $2" "$3}'
