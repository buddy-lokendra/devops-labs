#!/bin/bash
#=====================================================
# Script  : 06_website_check.sh
# Purpose : Check a website's HTTP status
# Author  : Lokendra Pandit
#=====================================================

read -r -p "Website URL likho (jaise https://example.com): " url

if [[ ! "$url" =~ ^https?:// ]]; then
    echo "Error: URL http:// ya https:// se shuru hona chahiye."
    exit 1
fi

if ! command -v curl >/dev/null 2>&1; then
    echo "Error: curl install nahi hai."
    exit 1
fi

http_code=$(curl -L -s -o /dev/null -w "%{http_code}" --max-time 10 "$url")

if [[ "$http_code" =~ ^[0-9]{3}$ ]] && (( http_code >= 200 && http_code < 400 )); then
    echo "Website reachable hai. HTTP status: $http_code"
else
    echo "Website check fail hua. HTTP status: ${http_code:-unknown}"
fi
