#!/bin/bash
#=====================================================
# Script  : 04_safe_cleanup.sh
# Purpose : Preview and confirm cleanup of old files
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Folder ka path likho: " folder
read -r -p "Kitne din se purani files dhoondhni hain? " days

if [[ ! -d "$folder" ]]; then
    echo "Error: folder nahi mila."
    exit 1
fi

if ! [[ "$days" =~ ^[0-9]+$ ]] || (( days < 1 )); then
    echo "Error: 1 ya usse bada poora number likho."
    exit 1
fi

echo
echo "Delete ke liye matching files:"
find "$folder" -type f -mtime +"$days" -print

read -r -p "Kya in files ko delete karna hai? (y/N): " confirm

if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
    find "$folder" -type f -mtime +"$days" -delete
    echo "Cleanup complete."
else
    echo "Koi file delete nahi ki."
fi
