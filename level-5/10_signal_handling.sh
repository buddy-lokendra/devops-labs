#!/bin/bash
#=====================================================
# Script  : 10_signal_handling.sh
# Purpose : Handle interrupt and termination signals
# Author  : Lokendra Pandit
#=====================================================

stop_script() {
    echo
    echo "Stop signal mila: $1"
    echo "Script safely band ho rahi hai..."
    exit "$2"
}

trap 'stop_script SIGINT 130' INT
trap 'stop_script SIGTERM 143' TERM

echo "Script shuru ho gayi."
echo "Rokne ke liye Ctrl+C dabao."

count=1

while true; do
    echo "Running... Count: $count"
    count=$((count + 1))
    sleep 2
done
