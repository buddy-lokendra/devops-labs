#!/bin/bash
#=====================================================
# Script  : 03_awk_report.sh
# Purpose : Read columns and calculate a total using awk
# Author  : Lokendra Pandit
#=====================================================

file="servers.txt"

if [[ ! -f "$file" || ! -r "$file" ]]; then
    echo "Error: file nahi mili ya read nahi ho sakti."
    exit 1
fi

echo "===== Server Report ====="

awk '
{
    printf "Server: %s | Value: %d\n", $1, $2
    total += $2
}
END {
    printf "Total: %d\n", total
}
' "$file"
