#!/bin/bash
#=====================================================
# Script  : 06_ping_check.sh
# Purpose : Check whether a host is reachable
# Author  : Lokendra Pandit
#=====================================================

read -p "Host ya IP address likho: " host

if [[ -z "$host" ]]; then
    echo "Error: host khaali nahi ho sakta."
    exit 1
fi

if ping -c 1 -W 2 "$host" &>/dev/null; then
    echo "Host '$host' reachable hai."
else
    echo "Host '$host' reachable nahi hai."
fi
