#!/bin/bash
#=====================================================
# Script  : 09_menu.sh
# Purpose : Show date, current user, or current folder from a menu
# Author  : Lokendra Pandit
#=====================================================

echo "1) Aaj ki date"
echo "2) Current user"
echo "3) Current folder"
read -p "Option chuno (1-3): " choice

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
    *)
        echo "Invalid option. 1, 2, ya 3 chuno."
        ;;
esac
