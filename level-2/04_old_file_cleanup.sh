#!/bin/bash
#=====================================================
# Script  : 04_old_file_cleanup.sh
# Purpose : Preview files older than a chosen number of days
# Author  : Lokendra Pandit
#=====================================================

read -p "Folder ka path likho: " folder
read -p "Kitne din se purani files dikhani hain? " days

if [[ ! -d "$folder" ]]; then
    echo "Error: folder nahi mila."
    exit 1
fi

if ! [[ "$days" =~ ^[0-9]+$ ]]; then
    echo "Error: din ki sankhya poora number honi chahiye."
    exit 1
fi

echo "Is folder mein $days din se purani files:"
find "$folder" -type f -mtime +"$days" -print
