#!/bin/bash
#=====================================================
# Script  : 02_argument_flags.sh
# Purpose : Read named command-line options
# Author  : Lokendra Pandit
#=====================================================

name=""
city=""

while [[ $# -gt 0 ]]; do
    case "$1" in
        --name)
            if [[ -z "${2:-}" ]]; then
                echo "Error: --name ke baad naam do."
                exit 1
            fi
            name="$2"
            shift 2
            ;;
        --city)
            if [[ -z "${2:-}" ]]; then
                echo "Error: --city ke baad shehar do."
                exit 1
            fi
            city="$2"
            shift 2
            ;;
        --help)
            echo "Usage: $0 --name NAME --city CITY"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Help ke liye: $0 --help"
            exit 1
            ;;
    esac
done

if [[ -z "$name" || -z "$city" ]]; then
    echo "Error: --name aur --city dono dena zaroori hai."
    echo "Usage: $0 --name NAME --city CITY"
    exit 1
fi

echo "Hello, $name!"
echo "Aapka shehar: $city"
