#!/bin/bash
#=====================================================
# Script  : 03_user_input.sh
# Purpose : Learn how to take input from the user
# Author  : Lokendra Pandit
#=====================================================

# User se naam poochho
read -p "Apna naam likho: " name

# User se city poochho
read -p "Apna shehar likho: " city

# Input ko output mein dikhao
echo
echo "Hello, $name!"
echo "Aap $city se ho."
