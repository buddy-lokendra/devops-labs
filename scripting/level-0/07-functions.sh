#!/bin/bash
#=====================================================
# Script  : 07_functions.sh
# Purpose : Learn how to create and call functions
# Author  : Lokendra Pandit
#=====================================================

# Function define karo
greet() {
    local name="$1"
    echo "Hello, $name!"
}

# Function call karo
greet "Lokendra"
greet "Aman"
