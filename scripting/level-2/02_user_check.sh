#!/bin/bash
#=====================================================
# Script  : 02_user_check.sh
# Purpose : Check whether a user exists on the system
# Author  : Lokendra Pandit
#=====================================================

read -p "Linux username likho: " username

if id "$username" &>/dev/null; then
    echo "User '$username' system par maujood hai."
else
    echo "User '$username' nahi mila."
fi
