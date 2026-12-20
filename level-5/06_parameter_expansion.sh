#!/bin/bash
#=====================================================
# Script  : 06_parameter_expansion.sh
# Purpose : Extract filename and extension using Bash
# Author  : Lokendra Pandit
#=====================================================

read -r -p "File ka naam likho (jaise report.txt): " file

if [[ -z "$file" ]]; then
    echo "Error: file ka naam khaali hai."
    exit 1
fi

# Path se sirf filename nikalo
filename="${file##*/}"

echo
echo "===== Filename Report ====="
echo "Full input : $file"
echo "Filename   : $filename"

if [[ "$filename" == *.* ]]; then
    name="${filename%.*}"
    extension="${filename##*.}"

    echo "Name       : $name"
    echo "Extension  : $extension"
else
    echo "Extension  : nahi hai"
fi
