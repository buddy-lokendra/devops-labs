#!/bin/bash
#=====================================================
# Script  : service_status.sh
# Purpose : Check whether important services are running
#           and restart them automatically if they are down
# Author  : Lokendra Pandit
# Usage   : ./service_status.sh [service1 service2 ...]
# Example : ./service_status.sh sshd crond firewalld
#=====================================================

# Use the services given as arguments; otherwise use a default list
if [ $# -gt 0 ]; then
    SERVICES=("$@")
else
    SERVICES=(sshd crond firewalld chronyd)
fi

# Terminal color codes for readable output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'   # Reset color

# Print the report header.
# Arg 1 : title of the report
print_header() {
    echo
    echo "=========================================================================="
    echo "  SERVICE STATUS REPORT - $1"
    echo "=========================================================================="
    echo "  Host : $(hostname)"
    echo "  Date : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "--------------------------------------------------------------------------"
    printf "%-22s %-12s %-10s %s\n" "SERVICE" "STATE" "ENABLED" "RESULT"
    echo "--------------------------------------------------------------------------"
}

# Check one service and restart it if it is not running.
# Arg 1 : service name (for example sshd)
check_service() {
    local svc="$1"
    local state enabled color result

    # If systemd does not know this service, report it and stop here
    if ! systemctl list-unit-files "${svc}.service" 2>/dev/null | grep -q "^${svc}.service"; then
        printf "%-22.22s %-12s %-10s " "$svc" "-" "-"
        echo -e "${YELLOW}NOT FOUND${NC}"
        return
    fi

    # Read the current state and the boot-time (enabled/disabled) setting
    state=$(systemctl is-active "$svc")
    enabled=$(systemctl is-enabled "$svc" 2>/dev/null)

    if [ "$state" = "active" ]; then
        # Service is healthy, nothing to do
        color=$GREEN
        result="RUNNING"
    else
        # Service is down: try to restart it, then check again
        sudo systemctl restart "$svc" 2>/dev/null
        sleep 2
        state=$(systemctl is-active "$svc")

        if [ "$state" = "active" ]; then
            color=$YELLOW
            result="RESTARTED"
        else
            color=$RED
            result="FAILED"
        fi
    fi

    printf "%-22.22s %-12s %-10s " "$svc" "$state" "$enabled"
    echo -e "${color}${result}${NC}"
}

# Check every service in the list and print a full report
check_all() {
    print_header "ALL MONITORED SERVICES"
    for svc in "${SERVICES[@]}"; do
        check_service "$svc"
    done
    echo "--------------------------------------------------------------------------"
}

# Show the default report first
check_all

# Interactive menu: keep asking until the user quits
while true; do
    echo
    echo "  MENU"
    echo "  1) Check all monitored services again"
    echo "  2) Check a single service by name"
    echo "  3) Show failed services on this system"
    echo "  q) Quit"
    read -rp "  Enter your choice: " choice

    case "$choice" in
        1)
            check_all
            ;;
        2)
            read -rp "  Enter service name: " name
            if [ -z "$name" ]; then
                echo "  Service name cannot be empty."
            else
                print_header "SINGLE SERVICE"
                check_service "$name"
                echo "--------------------------------------------------------------------------"
            fi
            ;;
        3)
            echo
            echo "  Failed services:"
            systemctl --failed --no-pager
            ;;
        q|Q)
            echo "  Goodbye!"
            break
            ;;
        *)
            echo "  Invalid choice. Please enter 1, 2, 3 or q."
            ;;
    esac
done
