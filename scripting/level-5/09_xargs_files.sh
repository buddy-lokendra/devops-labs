#!/bin/bash
#=====================================================
# Script  : 09_xargs_files.sh
# Purpose : Count lines in multiple text files using xargs
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Folder ka path likho: " folder

if [[ -z "$folder" || ! -d "$folder" ]]; then
    echo "Error: folder nahi mila."
    exit 1
fi

# Relative path ko find ke liye prepare karo
if [[ "$folder" != /* ]]; then
    folder="./$folder"
fi

echo "===== Text File Line Counts ====="

find "$folder" -maxdepth 1 -type f -name '*.txt' -print0 |
    xargs -0 -r wc -l --
