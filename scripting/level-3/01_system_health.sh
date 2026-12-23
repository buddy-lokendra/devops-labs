#!/bin/bash
#=====================================================
# Script  : 01_system_health.sh
# Purpose : Show basic CPU, memory, and disk health
# Author  : Lokendra Pandit
#=====================================================

echo "===== System Health Report ====="
echo "Hostname: $(hostname)"
echo "Date    : $(date '+%Y-%m-%d %H:%M:%S')"
echo

echo "===== CPU Load ====="
uptime
echo

echo "===== Memory Usage ====="
free -h
echo

echo "===== Root Disk Usage ====="
df -h /
