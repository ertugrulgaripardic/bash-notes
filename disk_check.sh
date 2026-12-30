#!/usr/bin/env bash
# Warn when a filesystem is fuller than a threshold.
# Usage: ./disk_check.sh [threshold_percent]   (default 85)
# Exit code: 0 = all fine, 1 = at least one filesystem over the threshold.
set -euo pipefail

threshold="${1:-85}"
status=0

# -P gives stable POSIX output, tail skips the header line
while read -r filesystem size used avail percent mount; do
    usage="${percent%\%}"
    if (( usage >= threshold )); then
        printf 'WARN  %s is %s%% full (%s used of %s) on %s\n' \
            "$mount" "$usage" "$used" "$size" "$filesystem"
        status=1
    fi
done < <(df -P -h -x tmpfs -x devtmpfs -x overlay | tail -n +2)

if (( status == 0 )); then
    echo "OK    all filesystems below ${threshold}%"
fi
exit "$status"
