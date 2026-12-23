#!/bin/bash
#=====================================================
# Script  : 04_arguments.sh
# Purpose : Learn how to use command-line arguments
# Author  : Lokendra Pandit
#=====================================================

# $1 pehla argument, $2 doosra argument
# $# batata hai ki kitne arguments diye gaye
name="$1"
city="$2"

echo "Pehla argument (name): $name"
echo "Doosra argument (city): $city"
echo "Total arguments: $#"
