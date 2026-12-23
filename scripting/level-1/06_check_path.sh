#!/bin/bash
#=====================================================
# Script  : 06_check_path.sh
# Purpose : Check whether a path is a file, folder, or missing
# Author  : Lokendra Pandit
#=====================================================

read -p "File ya folder ka path likho: " path

if [[ -f "$path" ]]; then
    echo "Yeh ek file hai."
elif [[ -d "$path" ]]; then
    echo "Yeh ek folder hai."
else
    echo "Yeh path maujood nahi hai."
fi
