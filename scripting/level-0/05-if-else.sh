#!/bin/bash
#=====================================================
# Script  : 05_if_else.sh
# Purpose : Learn how to use if/else conditions
# Author  : Lokendra Pandit
#=====================================================

read -p "Apni age likho: " age

if [[ "$age" -ge 18 ]]; then
    echo "Aap adult ho."
else
    echo "Aap 18 se chhote ho."
fi
