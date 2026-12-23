#!/bin/bash
#=====================================================
# Script  : system_info.sh
# Purpose : Show a clear report of system health:
#           OS, uptime, CPU, memory, swap and load,
#           with usage bars and color-coded status
# Author  : Lokendra Pandit
# Usage   : ./system_info.sh
#=====================================================

# Terminal color codes for readable output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'   # Reset color

# Return a color based on a usage percentage:
#   >= 80 -> red, >= 60 -> yellow, otherwise green
get_color() {
    if [ "$1" -ge 80 ]; then
        echo -e "$RED"
    elif [ "$1" -ge 60 ]; then
        echo -e "$YELLOW"
    else
        echo -e "$GREEN"
    fi
}

# Draw a text usage bar for a percentage.
# Arg 1 : percentage (0-100)
# Example: 45 -> [#########-----------]
draw_bar() {
    local pct=$1 width=20 filled i bar=""
    filled=$((pct * width / 100))
    for ((i = 0; i < width; i++)); do
        if [ "$i" -lt "$filled" ]; then bar+="#"; else bar+="-"; fi
    done
    echo "[$bar]"
}

# Print one row with a label and a value
# Arg 1 : label, Arg 2 : value
print_row() {
    printf "  %-16s : %s\n" "$1" "$2"
}

# Print a report header.
# Arg 1 : title of the report
print_header() {
    echo
    echo "=========================================================================="
    echo "  SYSTEM INFO REPORT - $1"
    echo "=========================================================================="
    echo "  Date : $(date '+%Y-%m-%d %H:%M:%S')"
    echo "--------------------------------------------------------------------------"
}

# Calculate real CPU usage by taking two readings of /proc/stat
# one second apart and comparing the busy and idle time.
get_cpu_usage() {
    local u1 n1 s1 i1 w1 q1 sq1 st1 u2 n2 s2 i2 w2 q2 sq2 st2
    local total1 total2 idle1 idle2 dt di

    # First reading (user nice system idle iowait irq softirq steal)
    read -r _ u1 n1 s1 i1 w1 q1 sq1 st1 _ < /proc/stat
    sleep 1
    # Second reading after one second
    read -r _ u2 n2 s2 i2 w2 q2 sq2 st2 _ < /proc/stat

    idle1=$((i1 + w1));  idle2=$((i2 + w2))
    total1=$((u1 + n1 + s1 + i1 + w1 + q1 + sq1 + st1))
    total2=$((u2 + n2 + s2 + i2 + w2 + q2 + sq2 + st2))

    dt=$((total2 - total1))   # total time passed
    di=$((idle2 - idle1))     # idle time passed

    # Avoid division by zero
    if [ "$dt" -le 0 ]; then
        echo 0
    else
        echo $(( (dt - di) * 100 / dt ))
    fi
}

# General system details: host, OS, kernel, IP and uptime
show_general() {
    local os ip

    # Read the OS name from /etc/os-release
    os=$(grep '^PRETTY_NAME=' /etc/os-release | cut -d'"' -f2)
    ip=$(hostname -I | awk '{print $1}')

    echo "  [ GENERAL ]"
    print_row "Hostname"   "$(hostname)"
    print_row "OS"         "$os"
    print_row "Kernel"     "$(uname -r)"
    print_row "IP Address" "${ip:-N/A}"
    print_row "Uptime"     "$(uptime -p | sed 's/^up //')"
    print_row "Last Boot"  "$(uptime -s)"
    echo "--------------------------------------------------------------------------"
}

# CPU details: model, cores, current usage and load average
show_cpu() {
    local model cores usage load1 load5 load15 color

    model=$(lscpu | awk -F': +' '/^Model name/ {print $2}')
    cores=$(nproc)

    # CPU usage measured over a 1-second interval
    usage=$(get_cpu_usage)

    # Load average for the last 1, 5 and 15 minutes
    read -r load1 load5 load15 _ < /proc/loadavg

    color=$(get_color "$usage")

    echo "  [ CPU ]"
    print_row "Model"        "$model"
    print_row "Cores"        "$cores"
    printf "  %-16s : " "CPU Usage"
    echo -e "${color}$(draw_bar "$usage") ${usage}%${NC}"
    print_row "Load Average" "${load1} (1m)  ${load5} (5m)  ${load15} (15m)"
    echo "--------------------------------------------------------------------------"
}

# Memory and swap details with usage bars
show_memory() {
    local total used avail pct color
    local stotal sused spct scolor

    # Values in MB: total, used and available memory
    read -r total used avail < <(free -m | awk '/^Mem:/ {print $2, $3, $7}')

    # Used % is calculated from available memory (more accurate than "free")
    pct=$(( (total - avail) * 100 / total ))
    color=$(get_color "$pct")

    echo "  [ MEMORY ]"
    print_row "Total"     "${total} MB"
    print_row "Used"      "$((total - avail)) MB"
    print_row "Available" "${avail} MB"
    printf "  %-16s : " "RAM Usage"
    echo -e "${color}$(draw_bar "$pct") ${pct}%${NC}"

    # Swap details (swap may be disabled, so check for zero)
    read -r stotal sused < <(free -m | awk '/^Swap:/ {print $2, $3}')
    if [ "$stotal" -eq 0 ]; then
        print_row "Swap" "Not configured"
    else
        spct=$(( sused * 100 / stotal ))
        scolor=$(get_color "$spct")
        printf "  %-16s : " "Swap Usage"
        echo -e "${scolor}$(draw_bar "$spct") ${spct}% (${sused}/${stotal} MB)${NC}"
    fi
    echo "--------------------------------------------------------------------------"
}

# Top 5 processes using the most memory
show_top_processes() {
    echo "  [ TOP 5 PROCESSES BY MEMORY ]"
    printf "  %-8s %-24s %-8s %-8s\n" "PID" "COMMAND" "CPU%" "MEM%"
    echo "  --------------------------------------------------"

    # --sort=-%mem sorts highest memory first; head keeps 5 rows
    ps -eo pid,comm,%cpu,%mem --sort=-%mem | tail -n +2 | head -n 5 | \
    while read -r pid cmd cpu mem; do
        printf "  %-8s %-24.24s %-8s %-8s\n" "$pid" "$cmd" "$cpu" "$mem"
    done
    echo "--------------------------------------------------------------------------"
}

# Show the full report as soon as the script starts
print_header "FULL REPORT"
show_general
show_cpu
show_memory

# Interactive menu: keep asking until the user quits
while true; do
    echo
    echo "  MENU"
    echo "  1) Full report"
    echo "  2) CPU and load"
    echo "  3) Memory and swap"
    echo "  4) Top 5 processes by memory"
    echo "  q) Quit"
    read -rp "  Enter your choice: " choice

    case "$choice" in
        1) print_header "FULL REPORT"; show_general; show_cpu; show_memory ;;
        2) print_header "CPU AND LOAD"; show_cpu ;;
        3) print_header "MEMORY AND SWAP"; show_memory ;;
        4) print_header "TOP PROCESSES"; show_top_processes ;;
        q|Q)
            echo "  Goodbye!"
            break
            ;;
        *)
            echo "  Invalid choice. Please enter 1, 2, 3, 4 or q."
            ;;
    esac
done
