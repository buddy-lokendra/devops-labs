#!/bin/bash
#=====================================================
# Script  : 07_csv_reader.sh
# Purpose : Read and display rows from a CSV file
# Author  : Lokendra Pandit
#=====================================================

read -p "CSV file ka path likho: " file

if [[ ! -f "$file" ]]; then
    echo "Error: file nahi mili."
    exit 1
fi

line_number=0

while IFS= read -r line || [[ -n "$line" ]]; do
    line_number=$((line_number + 1))
    echo "Row $line_number: $line"
done < "$file"
