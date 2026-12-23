#!/bin/bash
#=====================================================
# Script  : 08_log_filter.sh
# Purpose : Find a keyword in a log file
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Log file ka path likho: " file
read -r -p "Kaunsa keyword dhoondhna hai? " keyword

if [[ ! -f "$file" || ! -r "$file" ]]; then
    echo "Error: file nahi mili ya read nahi ho sakti."
    exit 1
fi

if [[ -z "$keyword" ]]; then
    echo "Error: keyword khaali nahi ho sakta."
    exit 1
fi

echo
echo "===== Matching Log Lines ====="
grep -inF -- "$keyword" "$file"

if [[ ${PIPESTATUS[0]} -eq 1 ]]; then
    echo "Is keyword ki koi matching line nahi mili."
fi
