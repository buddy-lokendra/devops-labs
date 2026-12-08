#!/bin/bash
#=====================================================
# Script  : 03_simple_calculator.sh
# Purpose : Perform basic arithmetic on two numbers
# Author  : Lokendra Pandit
#=====================================================

read -p "Pehla poora number likho: " first
read -p "Doosra poora number likho: " second

echo "Operation chuno: +  -  *  /"
read -p "Operation: " operator

case "$operator" in
    +)
        result=$((first + second))
        ;;
    -)
        result=$((first - second))
        ;;
    \*)
        result=$((first * second))
        ;;
    /)
        if (( second == 0 )); then
            echo "Error: zero se divide nahi kar sakte."
            exit 1
        fi
        result=$((first / second))
        ;;
    *)
        echo "Invalid operation."
        exit 1
        ;;
esac

echo "Result: $result"
