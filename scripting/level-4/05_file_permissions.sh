#!/bin/bash
#=====================================================
# Script  : 05_file_permissions.sh
# Purpose : Check file read, write, and execute permissions
# Author  : Lokendra Pandit
#=====================================================

read -r -p "File ka path likho: " file

if [[ ! -e "$file" ]]; then
    echo "Error: yeh path nahi mila."
    exit 1
fi

if [[ -d "$file" ]]; then
    echo "Yeh ek directory hai."
elif [[ -f "$file" ]]; then
    echo "Yeh ek regular file hai."
else
    echo "Yeh file ya directory ke alawa koi aur path hai."
fi

[[ -r "$file" ]] && echo "Read permission   : haan" || echo "Read permission   : nahi"
[[ -w "$file" ]] && echo "Write permission  : haan" || echo "Write permission  : nahi"
[[ -x "$file" ]] && echo "Execute permission: haan" || echo "Execute permission: nahi"
