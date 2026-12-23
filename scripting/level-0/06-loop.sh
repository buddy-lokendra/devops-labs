#!/bin/bash
#=====================================================
# Script  : 06_loops.sh
# Purpose : Learn how to use for and while loops
# Author  : Lokendra Pandit
#=====================================================

# for loop: har naam ke liye ek baar chalega
for name in Aman Ravi Neha; do
    echo "Hello, $name!"
done

echo

# while loop: jab tak count 3 ya usse kam hai, chalega
count=1

while [[ "$count" -le 3 ]]; do
    echo "Count: $count"
    count=$((count + 1))
done
