#!/bin/bash
#=====================================================
# Script  : 08_word_counter.sh
# Purpose : Count lines, words, and characters in a text file
# Author  : Lokendra Pandit
#=====================================================

read -p "Text file ka path likho: " file

if [[ ! -f "$file" ]]; then
    echo "Error: yeh file nahi mili."
    exit 1
fi

lines=$(wc -l < "$file")
words=$(wc -w < "$file")
characters=$(wc -m < "$file")

echo "Lines      : $lines"
echo "Words      : $words"
echo "Characters : $characters"
