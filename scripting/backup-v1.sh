#!/bin/bash
#=====================================================
# Script  : backup.sh
# Purpose : Create a date-stamped tar.gz backup of a
#           directory, list existing backups and verify
#           that a backup file is not corrupted
# Author  : Lokendra Pandit
# Usage   : ./backup.sh [source_dir] [backup_dir]
# Example : ./backup.sh /etc /home/user/backups
#=====================================================

# Source directory to back up (default: devops-labs repo)
SOURCE=${1:-$HOME/devops-labs}

# Directory where backups are stored (default: ~/backups)
BACKUP_DIR=${2:-$HOME/backups}

# Terminal color codes for readable output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'   # Reset color

# Print a report header.
# Arg 1 : title of the report
print_header() {
    echo
    echo "=========================================================================="
    echo "  BACKUP REPORT - $1"
    echo "=========================================================================="
    echo "  Host        : $(hostname)"
    echo "  Date        : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "  Source      : ${SOURCE}"
    echo "  Backup Dir  : ${BACKUP_DIR}"
    echo "--------------------------------------------------------------------------"
}

# Create a new backup of the source directory
create_backup() {
    local name file size

    # Stop if the source directory does not exist
    if [ ! -d "$SOURCE" ]; then
        echo -e "  ${RED}ERROR: Source directory '${SOURCE}' not found.${NC}"
        return 1
    fi

    # Create the backup directory if it is missing
    mkdir -p "$BACKUP_DIR"

    # Build the file name: <dirname>_<YYYYMMDD_HHMMSS>.tar.gz
    name=$(basename "$SOURCE")
    file="${BACKUP_DIR}/${name}_$(date +%Y%m%d_%H%M%S).tar.gz"

    print_header "CREATE BACKUP"

    # -C moves into the parent directory so the archive stores
    # a clean relative path instead of the full absolute path
    if tar -czf "$file" -C "$(dirname "$SOURCE")" "$name" 2>/dev/null; then
        size=$(du -h "$file" | cut -f1)
        echo -e "  Status      : ${GREEN}SUCCESS${NC}"
        echo "  File        : $(basename "$file")"
        echo "  Size        : ${size}"
    else
        echo -e "  Status      : ${RED}FAILED${NC}"
        rm -f "$file"   # Remove the incomplete archive
    fi
    echo "--------------------------------------------------------------------------"
}

# List all existing backups, newest first
list_backups() {
    local file size created count=0

    print_header "EXISTING BACKUPS"
    printf "%-42s %-10s %s\n" "BACKUP FILE" "SIZE" "CREATED"
    echo "--------------------------------------------------------------------------"

    # ls -t sorts by modification time (newest first)
    for file in $(ls -1t "$BACKUP_DIR"/*.tar.gz 2>/dev/null); do
        size=$(du -h "$file" | cut -f1)
        created=$(stat -c '%y' "$file" | cut -d'.' -f1)
        printf "%-42.42s %-10s %s\n" "$(basename "$file")" "$size" "$created"
        count=$((count + 1))
    done

    if [ "$count" -eq 0 ]; then
        echo -e "  ${YELLOW}No backups found.${NC}"
    else
        echo "--------------------------------------------------------------------------"
        echo "  Total backups: ${count}"
    fi
    echo "--------------------------------------------------------------------------"
}

# Verify that the latest backup can be read without errors
verify_latest() {
    local latest files

    # Pick the newest backup file
    latest=$(ls -1t "$BACKUP_DIR"/*.tar.gz 2>/dev/null | head -n 1)

    print_header "VERIFY LATEST BACKUP"

    if [ -z "$latest" ]; then
        echo -e "  ${YELLOW}No backups found to verify.${NC}"
    else
        echo "  File        : $(basename "$latest")"
        # tar -t lists the contents; a corrupted archive returns an error
        if files=$(tar -tzf "$latest" 2>/dev/null); then
            echo "  Files inside: $(echo "$files" | wc -l)"
            echo -e "  Status      : ${GREEN}OK (archive is valid)${NC}"
        else
            echo -e "  Status      : ${RED}CORRUPTED${NC}"
        fi
    fi
    echo "--------------------------------------------------------------------------"
}

# Take a backup as soon as the script starts
create_backup

# Interactive menu: keep asking until the user quits
while true; do
    echo
    echo "  MENU"
    echo "  1) Create a new backup"
    echo "  2) List existing backups"
    echo "  3) Verify the latest backup"
    echo "  q) Quit"
    read -rp "  Enter your choice: " choice

    case "$choice" in
        1) create_backup ;;
        2) list_backups ;;
        3) verify_latest ;;
        q|Q)
            echo "  Goodbye!"
            break
            ;;
        *)
            echo "  Invalid choice. Please enter 1, 2, 3 or q."
            ;;
    esac
done
