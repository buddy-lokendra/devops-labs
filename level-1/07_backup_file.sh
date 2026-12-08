#!/bin/bash
#=====================================================
# Script  : 07_backup_file.sh
# Purpose : Create a timestamped backup of a file
# Author  : Lokendra Pandit
#=====================================================

read -p "Backup ke liye file ka path likho: " file

if [[ ! -f "$file" ]]; then
    echo "Error: yeh file nahi mili."
    exit 1
fi

timestamp=$(date +%Y%m%d_%H%M%S)
backup="${file}.backup_${timestamp}"

cp -- "$file" "$backup"

echo "Backup ban gaya: $backup"
