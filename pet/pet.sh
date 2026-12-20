#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$PROJECT_ROOT/config/config.conf"

STATE_FILE="$PROJECT_ROOT/$STATE_FILE"
PREDICTION_FILE="$PROJECT_ROOT/data/predictions.json"
PET_STATUS_FILE="$PROJECT_ROOT/data/pet_status.json"
SECURITY_FILE="$PROJECT_ROOT/data/security_status.txt"

echo "======================================"
echo "           SYSPET THE SQUIRREL"
echo "======================================"

# Make sure SENSES has collected data.
if [ ! -f "$STATE_FILE" ]; then
    echo "ERROR: No system measurements found."
    echo "Start SENSES first."
    exit 1
fi

# Read a numeric value from the current-state JSON file.
get_value() {
    awk -F'"' -v key="$1" '
        $2 == key {
            value = $3
            gsub(/[:, ]/, "", value)
            print value
            exit
        }
    ' "$STATE_FILE"
}

cpu=$(get_value "cpu_percent")
ram=$(get_value "ram_percent")
disk=$(get_value "disk_percent")

# Check that the required measurements exist.
if [ -z "$cpu" ] || [ -z "$ram" ] || [ -z "$disk" ]; then
    echo "ERROR: Could not read system measurements."
    exit 1
fi

# Default security status.
security_status="normal"

# Read security status if another module has supplied it.
if [ -f "$SECURITY_FILE" ]; then
    security_status=$(cat "$SECURITY_FILE")
fi

# Default prediction status.
prediction_status="normal"

if [ -f "$PREDICTION_FILE" ]; then
    prediction_status=$(awk -F'"' '
        /"predicted_status"/ {
            print $4
            exit
        }
    ' "$PREDICTION_FILE")
fi

# Determine the squirrel's mood.
if [ "$security_status" = "alert" ]; then
    mood="angry"
    emoji="🐿️"
    message="Something suspicious was detected! GUARD DOG needs to investigate."

elif awk -v cpu="$cpu" -v ram="$ram" -v disk="$disk" \
    'BEGIN { exit !(cpu >= 90 || ram >= 90 || disk >= 95) }'; then
    mood="scared"
    emoji="😨"
    message="The system is under critical pressure! Please check its resources."

elif awk -v cpu="$cpu" -v ram="$ram" -v disk="$disk" \
    'BEGIN { exit !(cpu >= 80 || ram >= 80 || disk >= 85) }'; then
    mood="worried"
    emoji="😟"
    message="Resource usage is getting high. The squirrel is worried."

elif [ "$prediction_status" = "critical" ] ||
     [ "$prediction_status" = "warning" ]; then
    mood="worried"
    emoji="😟"
    message="The system may experience high resource usage soon."

elif awk -v cpu="$cpu" -v ram="$ram" -v disk="$disk" \
    'BEGIN { exit !(cpu >= 60 || ram >= 60 || disk >= 70) }'; then
    mood="curious"
    emoji="👀"
    message="The squirrel is keeping an eye on resource usage."

else
    mood="happy"
    emoji="🐿️"
    message="Everything looks good! The squirrel is happy."
fi

timestamp=$(date '+%Y-%m-%d %H:%M:%S')

# Save the squirrel's current mood.
cat > "$PET_STATUS_FILE" <<EOF
{
    "timestamp": "$timestamp",
    "mood": "$mood",
    "emoji": "$emoji",
    "message": "$message",
    "cpu_percent": $cpu,
    "ram_percent": $ram,
    "disk_percent": $disk,
    "security_status": "$security_status"
}
EOF

# Display the squirrel's mood.
echo
echo "The squirrel's current mood: $emoji $mood"
echo
echo "$message"
echo
echo "System condition:"
echo "CPU Usage: $cpu%"
echo "RAM Usage: $ram%"
echo "Disk Usage: $disk%"
echo
echo "Mood saved to: $PET_STATUS_FILE"
echo "======================================"
