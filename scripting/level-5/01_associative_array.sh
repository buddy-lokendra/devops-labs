#!/bin/bash
#=====================================================
# Script  : 01_associative_array.sh
# Purpose : Learn associative arrays in Bash
# Author  : Lokendra Pandit
#=====================================================

# Associative array declare karo
declare -A servers

# Key aur value set karo
servers[web]="192.168.1.10"
servers[database]="192.168.1.20"
servers[backup]="192.168.1.30"

# Ek specific value print karo
echo "Web server IP: ${servers[web]}"

echo
echo "===== Server Inventory ====="

# Saari keys par loop chalao
for key in "${!servers[@]}"; do
    echo "$key : ${servers[$key]}"
done

echo
echo "Total servers: ${#servers[@]}"
