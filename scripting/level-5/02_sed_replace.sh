#!/bin/bash
#=====================================================
# Script  : 02_sed_replace.sh
# Purpose : Replace text using sed
# Author  : Lokendra Pandit
#=====================================================

file="sample.conf"

if [[ ! -r "$file" ]]; then
    echo "Error: config file read nahi ho sakti."
    exit 1
fi

echo "===== Original Config ====="
cat "$file"

echo
echo "===== Updated Config Preview ====="

sed 's/development/production/g' "$file"
