#!/bin/bash
#=====================================================
# Script  : disk_usage_check.sh
# Purpose : Check disk usage of every filesystem, raise
#           alerts above a threshold, and let the user
#           view the data in different sorted views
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

# Collect disk data (mount, size, used, free, use%).
# Virtual filesystems (tmpfs, devtmpfs) and the header line are skipped.
get_disk_data() {
    df -h --output=target,size,used,avail,pcent -x tmpfs -x devtmpfs | tail -n +2
}

# Print a formatted report.
# Arg 1 : title of the report
# Input : disk data lines read from standard input
print_report() {
    local title="$1"

    echo
    echo "======================================================================"
    echo "  DISK USAGE REPORT - ${title}"
    echo "======================================================================"
    echo "  Host      : $(hostname)"
    echo "  Date      : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "  Threshold : ${THRESHOLD}%"
    echo "----------------------------------------------------------------------"
    printf "%-26s %-8s %-8s %-8s %-7s %s\n" \
           "MOUNT POINT" "SIZE" "USED" "FREE" "USE%" "STATUS"
    echo "----------------------------------------------------------------------"

    while read -r mount size used avail usage; do
        # Remove the "%" sign so the value can be compared as a number
        percent=${usage%\%}

        # Decide the status color and label:
        #   >= threshold        -> CRITICAL
        #   >= threshold - 10   -> WARNING
        #   otherwise           -> OK
        if [ "$percent" -ge "$THRESHOLD" ]; then
            color=$RED;    label="CRITICAL"
        elif [ "$percent" -ge $((THRESHOLD - 10)) ]; then
            color=$YELLOW; label="WARNING"
        else
            color=$GREEN;  label="OK"
        fi

        # Print one table row. "%-26.26s" cuts long mount names at 26
        # characters so columns never overlap. The color is applied
        # only to the status text so the alignment stays correct.
        printf "%-26.26s %-8s %-8s %-8s %-7s " "$mount" "$size" "$used" "$avail" "$usage"
        echo -e "${color}${label}${NC}"
    done

    echo "----------------------------------------------------------------------"
}

# Show the default report first (no sorting)
get_disk_data | print_report "DEFAULT VIEW"

# Interactive menu: keep asking until the user quits
while true; do
    echo
    echo "  MENU"
    echo "  1) Sort by highest disk usage"
    echo "  2) Sort by name"
    echo "  3) Show top 5 most used"
    echo "  q) Quit"
    read -rp "  Enter your choice: " choice

    case "$choice" in
        1)
            # Sort numerically on the 5th column (USE%), highest first
            get_disk_data | sort -k5 -n -r | print_report "SORTED BY USAGE (HIGH TO LOW)"
            ;;
        2)
            # Sort alphabetically on the 1st column (mount point)
            get_disk_data | sort -k1 | print_report "SORTED BY NAME"
            ;;
        3)
            # Sort by usage, then keep only the first 5 rows
            get_disk_data | sort -k5 -n -r | head -n 5 | print_report "TOP 5 MOST USED"
            ;;
        q|Q)
            echo "  Goodbye!"
            break
            ;;
        *)
            echo "  Invalid choice. Please enter 1, 2, 3 or q."
            ;;
    esac
done
