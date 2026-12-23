#!/bin/bash
#=====================================================
# Script  : 08_error_output.sh
# Purpose : Separate normal output and error messages
# Author  : Lokendra Pandit
#=====================================================

read -r -p "File ka path likho: " file

if [[ -f "$file" ]]; then
    echo "File mil gayi: $file"
    echo "File ki details:"
    ls -l -- "$file"
else
    echo "Error: file nahi mili: $file" >&2
    exit 1
fi
