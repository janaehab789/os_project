
#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$PROJECT_ROOT/config/config.conf"

STATE_FILE="$PROJECT_ROOT/data/current_state.json"
PREDICTION_FILE="$PROJECT_ROOT/data/predictions.json"
SECURITY_FILE="$PROJECT_ROOT/data/security_status.txt"
ALERT_FILE="$PROJECT_ROOT/data/alerts.log"

mkdir -p "$PROJECT_ROOT/data"
touch "$ALERT_FILE"

if [ ! -f "$STATE_FILE" ]; then
    echo "ERROR: Current system state not found."
    exit 1
fi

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

if [ -z "$cpu" ] || [ -z "$ram" ] || [ -z "$disk" ]; then
    echo "ERROR: Could not read system measurements."
    exit 1
fi

timestamp=$(date '+%Y-%m-%d %H:%M:%S')
alerts_found=0

echo "======================================"
echo "            SYSPET ALERTS"
echo "======================================"

check_limit() {
    resource="$1"
    value="$2"
    limit="$3"

    if awk -v value="$value" -v limit="$limit" \
        'BEGIN { exit !(value >= limit) }'; then
        message="WARNING: $resource usage is high ($value%)."
        echo "$timestamp - $message" | tee -a "$ALERT_FILE"
        alerts_found=$((alerts_found + 1))
    fi
}

check_limit "CPU" "$cpu" "$CPU_WARNING_LIMIT"
check_limit "RAM" "$ram" "$RAM_WARNING_LIMIT"
check_limit "Disk" "$disk" 90

if [ -f "$PREDICTION_FILE" ]; then
    while IFS=' ' read -r resource status; do
        if [ "$status" = "critical" ] || [ "$status" = "warning" ]; then
            message="WARNING: BRAIN predicts $resource status will be $status."
            echo "$timestamp - $message" | tee -a "$ALERT_FILE"
            alerts_found=$((alerts_found + 1))
        fi
    done < <(
        awk -F'"' '
            /"cpu": \{/ { resource = "CPU" }
            /"ram": \{/ { resource = "RAM" }
            /"disk": \{/ { resource = "Disk" }
            /"predicted_status"/ {
                print resource, $4
            }
        ' "$PREDICTION_FILE"
    )
fi

if [ -f "$SECURITY_FILE" ]; then
    security_status=$(cat "$SECURITY_FILE")

    if [ "$security_status" = "alert" ]; then
        message="SECURITY ALERT: GUARD DOG detected suspicious activity."
        echo "$timestamp - $message" | tee -a "$ALERT_FILE"
        alerts_found=$((alerts_found + 1))
    elif [ "$security_status" = "incomplete" ]; then
        message="WARNING: GUARD DOG could not complete all security checks."
        echo "$timestamp - $message" | tee -a "$ALERT_FILE"
        alerts_found=$((alerts_found + 1))
    fi
fi

if [ "$alerts_found" -eq 0 ]; then
    echo "No alerts. Your system is running normally."
else
    echo
    echo "Total alerts detected: $alerts_found"
fi

echo "Alert log: $ALERT_FILE"
echo "======================================"
