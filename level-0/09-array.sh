#!/bin/bash
#=====================================================
# Script  : 09_arrays.sh
# Purpose : Learn how to create and use arrays
# Author  : Lokendra Pandit
#=====================================================

# Array banao
fruits=("apple" "banana" "mango")

# Index 0 se shuru hota hai
echo "Pehla fruit: ${fruits[0]}"
echo "Doosra fruit: ${fruits[1]}"

# Saare items print karo
echo "Saare fruits: ${fruits[@]}"

# Array mein items ki ginti
echo "Total fruits: ${#fruits[@]}"

# Har item ke liye loop chalao
for fruit in "${fruits[@]}"; do
    echo "Fruit: $fruit"
done
