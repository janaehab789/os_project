#!/bin/bash

echo "Checking listening network ports..."

if ! command -v ss >/dev/null 2>&1; then
    echo "ERROR: The ss command is not available."
    exit 2
fi

ports=$(ss -tuln)

if [ -z "$ports" ]; then
    echo "No listening ports found."
    exit 0
fi

echo "$ports"

echo
echo "Port check completed."
