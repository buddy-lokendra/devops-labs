#!/bin/bash
#=====================================================
# Script  : 04_multiplication_table.sh
# Purpose : Print the multiplication table of a number
# Author  : Lokendra Pandit
#=====================================================

read -p "Kis number ka table chahiye? " number

for i in {1..10}; do
    result=$((number * i))
    echo "$number x $i = $result"
done
