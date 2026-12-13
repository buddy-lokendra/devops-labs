#!/bin/bash
#=====================================================
# Script  : 03_trap_cleanup.sh
# Purpose : Clean up a temporary file when the script exits
# Author  : Lokendra Pandit
#=====================================================

temp_file=$(mktemp)

cleanup() {
    echo
    echo "Temporary file saaf kar rahe hain..."
    rm -f -- "$temp_file"
}

# EXIT par cleanup; INT par bhi exit karke EXIT cleanup chalao
trap cleanup EXIT
trap 'exit 130' INT

echo "Temporary file: $temp_file"
echo "Is file mein practice text likh rahe hain..."
echo "Temporary practice data" > "$temp_file"

echo "5 seconds baad script khatam hogi. Ctrl+C se pehle bhi rok sakte ho."
sleep 5

echo "Script khatam."
