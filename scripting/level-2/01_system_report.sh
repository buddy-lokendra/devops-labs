#!/bin/bash
#=====================================================
# Script  : 01_system_report.sh
# Purpose : Display a basic system report
# Author  : Lokendra Pandit
#=====================================================

echo "===== System Report ====="
echo "Hostname : $(hostname)"
echo "Date     : $(date '+%Y-%m-%d %H:%M:%S')"
echo "Uptime   : $(uptime -p)"

echo
echo "===== Disk Usage ====="
df -h /
