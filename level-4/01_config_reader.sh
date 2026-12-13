#!/bin/bash
#=====================================================
# Script  : 01_config_reader.sh
# Purpose : Read simple KEY=VALUE settings from a config file
# Author  : Lokendra Pandit
#=====================================================

config_file="${1:-app.conf}"

if [[ ! -f "$config_file" || ! -r "$config_file" ]]; then
    echo "Error: config file nahi mili ya read nahi ho sakti: $config_file"
    exit 1
fi

while IFS='=' read -r key value || [[ -n "$key$value" ]]; do
    # Blank lines aur comments skip karo
    [[ -z "$key" || "$key" == \#* ]] && continue

    # Key/value ke aas-paas ke extra spaces hatao
    key="${key//[[:space:]]/}"
    value="${value#"${value%%[![:space:]]*}"}"
    value="${value%"${value##*[![:space:]]}"}"

    printf '%s = %s\n' "$key" "$value"
done < "$config_file"
