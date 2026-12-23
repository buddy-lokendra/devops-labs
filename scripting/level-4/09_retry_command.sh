#!/bin/bash
#=====================================================
# Script  : 09_retry_command.sh
# Purpose : Retry a command a limited number of times
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Retry count (1-5): " max_attempts

if ! [[ "$max_attempts" =~ ^[1-5]$ ]]; then
    echo "Error: 1 se 5 ke beech number do."
    exit 1
fi

read -r -p "Practice command likho (true ya false): " command_name

if [[ "$command_name" != "true" && "$command_name" != "false" ]]; then
    echo "Is practice script mein sirf true ya false allowed hai."
    exit 1
fi

attempt=1

while (( attempt <= max_attempts )); do
    echo "Attempt $attempt of $max_attempts..."

    if "$command_name"; then
        echo "Command safal hua."
        exit 0
    fi

    attempt=$((attempt + 1))
    (( attempt <= max_attempts )) && sleep 1
done

echo "Command $max_attempts attempts ke baad bhi fail hua."
exit 1
