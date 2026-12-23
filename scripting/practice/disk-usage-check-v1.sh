#!/bin/bash
#=====================================================
# Script  : disk_usage_check.sh
# Purpose : Check disk usage of every filesystem and
#           raise an alert when it crosses a threshold
# Author  : Lokendra Pandit
# Usage   : ./disk_usage_check.sh [threshold]
# Example : ./disk_usage_check.sh 80
#=====================================================

# Use the first argument as the threshold; default to 80%
THRESHOLD=${1:-80}

# Terminal color codes for readable output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'   # Reset color

# Print the report header
echo "=============================================="
echo "        DISK USAGE REPORT"
echo "=============================================="
echo "Host      : $(hostname)"
echo "Date      : $(date '+%Y-%m-%d %H:%M:%S')"
echo "Threshold : ${THRESHOLD}%"
echo "----------------------------------------------"
printf "%-25s %-8s %-10s\n" "FILESYSTEM" "USED%" "STATUS"
echo "----------------------------------------------"

# Read disk usage, skipping virtual filesystems (tmpfs, devtmpfs)
# and removing the header line
df -h --output=target,pcent -x tmpfs -x devtmpfs | tail -n +2 | while read mount usage; do

    # Strip the "%" sign so the value can be compared as a number
    percent=${usage%\%}

    # Decide the status based on the threshold:
    #   >= threshold         -> CRITICAL
    #   >= threshold - 10    -> WARNING
    #   otherwise            -> OK
    if [ "$percent" -ge "$THRESHOLD" ]; then
        status="${RED}CRITICAL${NC}"
    elif [ "$percent" -ge $((THRESHOLD - 10)) ]; then
        status="${YELLOW}WARNING${NC}"
    else
        status="${GREEN}OK${NC}"
    fi

    # Print one row of the table
    printf "%-25s %-8s " "$mount" "$usage"
    echo -e "$status"
done

echo "----------------------------------------------"
echo "Check complete."
