#!/bin/bash
#=====================================================
# Script  : 10_file_check.sh
# Purpose : Learn how to check files and folders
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
