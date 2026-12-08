#!/bin/bash
#=====================================================
# Script  : 02_even_odd.sh
# Purpose : Check whether a number is even or odd
# Author  : Lokendra Pandit
#=====================================================

read -p "Ek poora number likho: " number

if (( number % 2 == 0 )); then
    echo "$number even number hai."
else
    echo "$number odd number hai."
fi
