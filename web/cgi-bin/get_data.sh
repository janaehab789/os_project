#!/bin/bash
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
STATE_FILE="$PROJECT_ROOT/data/current_state.json"
PREDICTION_FILE="$PROJECT_ROOT/data/predictions.json"
PET_FILE="$PROJECT_ROOT/data/pet_status.json"
SECURITY_FILE="$PROJECT_ROOT/data/security_status.txt"
HISTORY_FILE="$PROJECT_ROOT/data/history.csv"
ALERT_FILE="$PROJECT_ROOT/data/alerts.log"

echo "Content-Type: application/json"
echo "Cache-Control: no-store"
echo

json_file() {
    if [ -r "$1" ] && [ -s "$1" ]; then cat "$1"; else printf '{}'; fi
}

printf '{'
printf '"system":'; json_file "$STATE_FILE"
printf ',"predictions":'; json_file "$PREDICTION_FILE"
printf ',"pet":'; json_file "$PET_FILE"

printf ',"security_status":'
if [ -r "$SECURITY_FILE" ]; then
    status=$(tr -d '\r\n' < "$SECURITY_FILE")
    printf '"%s"' "$status"
else
    printf 'null'
fi

printf ',"history":['
if [ -r "$HISTORY_FILE" ]; then
    tail -n 40 "$HISTORY_FILE" | awk -F',' 'NR>1 && NF>=8 {
        gsub(/\\\\/, "\\\\\\\\", $1)
        gsub(/"/, "\\\\\"", $1)
        if (count++) printf ","
        printf "{\\\"timestamp\\\":\\\"%s\\\",\\\"cpu_percent\\\":%s,\\\"ram_percent\\\":%s,\\\"disk_percent\\\":%s}", $1, $2+0, $3+0, $6+0
    }'
printf ']'

printf ',"alerts":['
if [ -r "$ALERT_FILE" ]; then
    tail -n 8 "$ALERT_FILE" | awk '
        BEGIN { first=1 }
        {
            gsub(/\\/, "\\\\")
            gsub(/"/, "\\\"")
            if (!first) printf ","
            printf "\"%s\"", $0
            first=0
        }
    '
fi
printf ']}'
