#!/bin/bash
#=====================================================
# Script  : 03_folder_backup.sh
# Purpose : Create a compressed backup of a folder
# Author  : Lokendra Pandit
#=====================================================

read -p "Backup ke liye folder ka path likho: " source_dir

if [[ ! -d "$source_dir" ]]; then
    echo "Error: folder nahi mila."
    exit 1
fi

timestamp=$(date +%Y%m%d_%H%M%S)
folder_name=$(basename "$source_dir")
backup_file="${folder_name}_backup_${timestamp}.tar.gz"

tar -czf "$backup_file" -C "$(dirname "$source_dir")" "$folder_name"

if [[ $? -eq 0 ]]; then
    echo "Backup ban gaya: $backup_file"
else
    echo "Error: backup nahi ban paya."
    exit 1
fi
