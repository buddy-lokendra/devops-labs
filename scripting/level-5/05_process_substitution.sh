#!/bin/bash
#=====================================================
# Script  : 05_process_substitution.sh
# Purpose : Compare sorted files using process substitution
# Author  : Lokendra Pandit
#=====================================================

file1="servers_a.txt"
file2="servers_b.txt"

if [[ ! -f "$file1" || ! -r "$file1" ||
      ! -f "$file2" || ! -r "$file2" ]]; then
    echo "Error: dono files readable honi chahiye."
    exit 1
fi

echo "===== File Comparison ====="

diff <(sort "$file1") <(sort "$file2")
status=$?

if (( status == 0 )); then
    echo "Dono files ka sorted content same hai."
elif (( status == 1 )); then
    echo "Dono files mein difference mila."
else
    echo "Error: files compare nahi ho payi."
    exit 1
fi
