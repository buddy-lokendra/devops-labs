#!/bin/bash
#=====================================================
# Script  : 03_smart_backup.sh
# Purpose : Create and verify a compressed folder backup
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Backup ke liye folder ka path likho: " source_dir

if [[ ! -d "$source_dir" ]]; then
    echo "Error: folder nahi mila."
    exit 1
fi

timestamp=$(date +%Y%m%d_%H%M%S)
folder_name=$(basename "$source_dir")
backup_file="${folder_name}_backup_${timestamp}.tar.gz"

if tar -czf "$backup_file" -C "$(dirname "$source_dir")" "$folder_name"; then
    if tar -tzf "$backup_file" >/dev/null; then
        echo "Backup ban gaya aur verify bhi ho gaya:"
        echo "$backup_file"
    else
        echo "Error: backup bana, lekin verify nahi hua."
        exit 1
    fi
else
    echo "Error: backup nahi ban paya."
    exit 1
fi
