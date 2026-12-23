#!/bin/bash
#=====================================================
# Script  : log_cleanup.sh
# Purpose : Find and delete log files older than N days.
#           It shows a preview first and asks for
#           confirmation before deleting anything.
# Author  : Lokendra Pandit
# Usage   : ./log_cleanup.sh [log_dir] [days]
# Example : ./log_cleanup.sh /var/log/myapp 7
#=====================================================

# Directory that contains the logs (default: ~/test_logs)
LOG_DIR=${1:-$HOME/test_logs}

# Files older than this many days are treated as old (default: 7)
DAYS=${2:-7}

# Terminal color codes for readable output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'   # Reset color

# Safety check: never run on an empty path or on the root directory
if [ -z "$LOG_DIR" ] || [ "$LOG_DIR" = "/" ]; then
    echo -e "${RED}ERROR: Unsafe log directory '${LOG_DIR}'. Exiting.${NC}"
    exit 1
fi

# Print a report header.
# Arg 1 : title of the report
print_header() {
    echo
    echo "=========================================================================="
    echo "  LOG CLEANUP REPORT - $1"
    echo "=========================================================================="
    echo "  Host      : $(hostname)"
    echo "  Date      : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "  Log Dir   : ${LOG_DIR}"
    echo "  Older Than: ${DAYS} days"
    echo "--------------------------------------------------------------------------"
}

# Show all old log files in a table (nothing is deleted here)
preview_old_logs() {
    local name bytes mtime age count=0 total=0
    local now
    now=$(date +%s)

    print_header "PREVIEW (NO FILES DELETED)"

    # Stop if the log directory does not exist
    if [ ! -d "$LOG_DIR" ]; then
        echo -e "  ${RED}ERROR: Directory '${LOG_DIR}' not found.${NC}"
        echo "--------------------------------------------------------------------------"
        return 1
    fi

    printf "%-40s %-10s %s\n" "FILE NAME" "SIZE" "AGE (DAYS)"
    echo "--------------------------------------------------------------------------"

    # find prints: name, size in bytes, modification time (epoch seconds)
    while read -r name bytes mtime; do
        age=$(( (now - ${mtime%.*}) / 86400 ))
        printf "%-40.40s %-10s %s\n" "$name" "$(numfmt --to=iec "$bytes")" "$age"
        count=$((count + 1))
        total=$((total + bytes))
    done < <(find "$LOG_DIR" -type f -name "*.log" -mtime +"$DAYS" -printf '%f %s %T@\n' | sort)

    echo "--------------------------------------------------------------------------"
    if [ "$count" -eq 0 ]; then
        echo -e "  ${GREEN}No log files older than ${DAYS} days. Nothing to clean.${NC}"
    else
        echo -e "  ${YELLOW}Files to delete : ${count}${NC}"
        echo -e "  ${YELLOW}Space to free   : $(numfmt --to=iec "$total")${NC}"
    fi
    echo "--------------------------------------------------------------------------"
}

# Delete old log files after asking for confirmation
delete_old_logs() {
    local count answer

    # Count how many files match before deleting
    count=$(find "$LOG_DIR" -type f -name "*.log" -mtime +"$DAYS" 2>/dev/null | wc -l)

    if [ "$count" -eq 0 ]; then
        echo -e "  ${GREEN}Nothing to delete.${NC}"
        return
    fi

    # Ask for confirmation; only "y" or "Y" continues
    read -rp "  Delete ${count} file(s) older than ${DAYS} days? (y/N): " answer
    if [[ "$answer" =~ ^[Yy]$ ]]; then
        find "$LOG_DIR" -type f -name "*.log" -mtime +"$DAYS" -delete
        echo -e "  ${GREEN}Deleted ${count} file(s) successfully.${NC}"
    else
        echo -e "  ${YELLOW}Cancelled. No files were deleted.${NC}"
    fi
}

# Create sample log files (old and new) so the script can be tested safely
create_sample_logs() {
    local d

    mkdir -p "$LOG_DIR"

    # Create files with different ages: 1, 3, 8, 15 and 30 days old
    for d in 1 3 8 15 30; do
        echo "Sample log data for testing - ${d} days old" > "${LOG_DIR}/app_${d}days.log"
        touch -d "${d} days ago" "${LOG_DIR}/app_${d}days.log"
    done

    echo -e "  ${GREEN}Created 5 sample log files in ${LOG_DIR}${NC}"
}

# Show the preview as soon as the script starts
preview_old_logs

# Interactive menu: keep asking until the user quits
while true; do
    echo
    echo "  MENU"
    echo "  1) Preview old log files"
    echo "  2) Delete old log files"
    echo "  3) Create sample test logs"
    echo "  q) Quit"
    read -rp "  Enter your choice: " choice

    case "$choice" in
        1) preview_old_logs ;;
        2) delete_old_logs ;;
        3) create_sample_logs ;;
        q|Q)
            echo "  Goodbye!"
            break
            ;;
        *)
            echo "  Invalid choice. Please enter 1, 2, 3 or q."
            ;;
    esac
done
