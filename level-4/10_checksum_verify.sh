#!/bin/bash
#=====================================================
# Script  : 10_checksum_verify.sh
# Purpose : Create and verify a file's SHA-256 checksum
# Author  : Lokendra Pandit
#=====================================================

if ! command -v sha256sum >/dev/null 2>&1; then
    echo "Error: sha256sum command nahi mila."
    exit 1
fi

echo "1) Checksum save karo"
echo "2) Checksum verify karo"
read -r -p "Option chuno (1-2): " choice

case "$choice" in
    1)
        read -r -p "File ka path likho: " file

        if [[ ! -f "$file" || ! -r "$file" ]]; then
            echo "Error: file nahi mili ya read nahi ho sakti."
            exit 1
        fi

        sha256sum "$file" > "${file}.sha256"
        echo "Checksum save hua: ${file}.sha256"
        ;;
    2)
        read -r -p "File ka path likho: " file
        checksum_file="${file}.sha256"

        if [[ ! -f "$file" || ! -r "$file" ]]; then
            echo "Error: file nahi mili ya read nahi ho sakti."
            exit 1
        fi

        if [[ ! -f "$checksum_file" ]]; then
            echo "Error: checksum file nahi mili: $checksum_file"
            exit 1
        fi

        if sha256sum --check "$checksum_file"; then
            echo "File checksum match karta hai."
        else
            echo "Warning: file badli hai ya checksum match nahi hua."
            exit 1
        fi
        ;;
    *)
        echo "Invalid option."
        exit 1
        ;;
esac
