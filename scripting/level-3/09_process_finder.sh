#!/bin/bash
#=====================================================
# Script  : 09_process_finder.sh
# Purpose : Find running processes by name or keyword
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Process ka naam ya keyword likho: " keyword

if [[ -z "$keyword" ]]; then
    echo "Error: keyword khaali nahi ho sakta."
    exit 1
fi

echo
echo "===== Matching Processes ====="

if pgrep -af -- "$keyword"; then
    echo "Search complete."
else
    echo "Is keyword se koi process nahi mila."
fi
