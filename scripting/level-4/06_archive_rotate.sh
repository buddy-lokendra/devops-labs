#!/bin/bash
#=====================================================
# Script  : 06_archive_rotate.sh
# Purpose : Keep the newest archives and offer to remove older ones
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Archive folder ka path likho: " archive_dir
keep=3

if [[ ! -d "$archive_dir" ]]; then
    echo "Error: folder nahi mila."
    exit 1
fi

mapfile -t archives < <(
    find "$archive_dir" -maxdepth 1 -type f -name '*.tar.gz' -printf '%T@ %p\n' |
        sort -nr |
        cut -d' ' -f2-
)

if (( ${#archives[@]} <= keep )); then
    echo "Kul ${#archives[@]} archive hain. Sabhi rakhe jayenge."
    exit 0
fi

echo "Yeh purane archives remove ho sakte hain:"
printf '%s\n' "${archives[@]:keep}"

read -r -p "Inhe delete karna hai? (y/N): " confirm

if [[ "$confirm" == "y" || "$confirm" == "Y" ]]; then
    for archive in "${archives[@]:keep}"; do
        rm -- "$archive" || exit 1
        echo "Deleted: $archive"
    done
else
    echo "Koi archive delete nahi kiya."
fi
