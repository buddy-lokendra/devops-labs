#!/bin/bash
#=====================================================
# Script  : 01_greet_user.sh
# Purpose : Greet the user based on the time of day
# Author  : Lokendra Pandit
#=====================================================

read -p "Apna naam likho: " name
hour=$(date +%H)

if [[ "$hour" -lt 12 ]]; then
    greeting="Good morning"
elif [[ "$hour" -lt 17 ]]; then
    greeting="Good afternoon"
else
    greeting="Good evening"
fi

echo "$greeting, $name!"
