#!/bin/bash
#=====================================================
# Script  : 07_parallel_jobs.sh
# Purpose : Run two jobs in parallel and check their results
# Author  : Lokendra Pandit
#=====================================================

job_one() {
    echo "Job 1 shuru"
    sleep 2
    echo "Job 1 complete"
}

job_two() {
    echo "Job 2 shuru"
    sleep 3
    echo "Job 2 complete"
}

job_one &
pid_one=$!

job_two &
pid_two=$!

echo "Dono jobs background mein chal rahe hain."

wait "$pid_one"
status_one=$?

wait "$pid_two"
status_two=$?

echo
echo "Job 1 exit code: $status_one"
echo "Job 2 exit code: $status_two"

if (( status_one == 0 && status_two == 0 )); then
    echo "Dono jobs safal rahe."
else
    echo "Kam se kam ek job fail hua."
    exit 1
fi
