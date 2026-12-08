#!/bin/bash
#=====================================================
# Script  : 08_case.sh
# Purpose : Learn how to use the case statement
# Author  : Lokendra Pandit
#=====================================================

read -p "Ek option chuno (start/stop/status): " action

case "$action" in
    start)
        echo "Service start ho rahi hai..."
        ;;
    stop)
        echo "Service stop ho rahi hai..."
        ;;
    status)
        echo "Service ka status check ho raha hai..."
        ;;
    *)
        echo "Invalid option. start, stop, ya status chuno."
        ;;
esac
