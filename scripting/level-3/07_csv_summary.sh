#!/bin/bash
#=====================================================
# Script  : 07_csv_summary.sh
# Purpose : Count rows and columns in a simple CSV file
# Author  : Lokendra Pandit
#=====================================================

read -r -p "CSV file ka path likho: " file

if [[ ! -f "$file" || ! -r "$file" ]]; then
    echo "Error: file nahi mili ya read nahi ho sakti."
    exit 1
fi

rows=$(wc -l < "$file")

if (( rows == 0 )); then
    echo "CSV file khaali hai."
    exit 0
fi

columns=$(head -n 1 "$file" | awk -F',' '{ print NF }')

echo "Rows (header samet): $rows"
echo "Columns (header se): $columns"
