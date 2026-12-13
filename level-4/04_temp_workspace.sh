#!/bin/bash
#=====================================================
# Script  : 04_temp_workspace.sh
# Purpose : Create and automatically remove a temp folder
# Author  : Lokendra Pandit
#=====================================================

temp_dir=$(mktemp -d) || {
    echo "Error: temporary folder nahi ban paya."
    exit 1
}

cleanup() {
    rm -rf -- "$temp_dir"
    echo "Temporary folder saaf ho gaya."
}

trap cleanup EXIT

echo "Temporary folder: $temp_dir"

# Practice ke liye temporary folder mein file banao
echo "Yeh temporary practice file hai." > "$temp_dir/example.txt"

echo "Folder ke andar ki files:"
ls -l "$temp_dir"

echo "5 seconds baad script khatam hogi..."
sleep 5
