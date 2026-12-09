#!/bin/bash
#=====================================================
# Script  : 10_menu_toolkit.sh
# Purpose : Run simple system commands from a menu
# Author  : Lokendra Pandit
#=====================================================

echo "===== System Toolkit ====="
echo "1) Aaj ki date"
echo "2) Current user"
echo "3) Current folder"
echo "4) Root disk usage"
echo "5) Exit"

read -p "Option chuno (1-5): " choice

case "$choice" in
    1)
        date
        ;;
    2)
        whoami
        ;;
    3)
        pwd
        ;;
    4)
        df -h /
        ;;
    5)
        echo "Toolkit band ho raha hai."
        ;;
    *)
        echo "Invalid option. 1 se 5 ke beech chuno."
        ;;
esac
