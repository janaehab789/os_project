#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

STATE_FILE="$PROJECT_ROOT/data/current_state.json"
PREDICTION_FILE="$PROJECT_ROOT/data/predictions.json"
PET_STATUS_FILE="$PROJECT_ROOT/data/pet_status.json"

# Send the HTTP response header.
echo "Content-Type: application/json"
echo "Cache-Control: no-store"
echo

# Return an empty JSON object if a file does not exist.
read_json() {
    if [ -r "$1" ]; then
        cat "$1"
    else
        echo "{}"
    fi
}

echo "{"
echo '"system":'
read_json "$STATE_FILE"
echo ","

echo '"predictions":'
read_json "$PREDICTION_FILE"
echo ","

echo '"pet":'
read_json "$PET_STATUS_FILE"

echo
echo "}"
