#!/bin/bash
#=====================================================
# Script  : 05_countdown.sh
# Purpose : Count down from a chosen number to zero
# Author  : Lokendra Pandit
#=====================================================

read -p "Countdown kis number se shuru karein? " number

while (( number >= 0 )); do
    echo "$number"
    number=$((number - 1))
    sleep 1
done

echo "Time's up!"
