
#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

STATE_FILE="$PROJECT_ROOT/data/current_state.json"
PREDICTION_FILE="$PROJECT_ROOT/data/predictions.json"
PET_FILE="$PROJECT_ROOT/data/pet_status.json"
SECURITY_FILE="$PROJECT_ROOT/data/security_status.txt"
HISTORY_FILE="$PROJECT_ROOT/data/history.csv"
ALERT_FILE="$PROJECT_ROOT/data/alerts.log"

REPORT_FILE="$PROJECT_ROOT/reports/system_report.html"

mkdir -p "$PROJECT_ROOT/reports"

get_value() {
    awk -F'"' -v key="$1" '
        $2 == key {
            value = $3
            gsub(/[:, ]/, "", value)
            print value
            exit
        }
    ' "$1"
}

if [ ! -f "$STATE_FILE" ]; then
    echo "ERROR: No system measurements found. Start SENSES first."
    exit 1
fi

timestamp=$(get_value "$STATE_FILE" "timestamp")
cpu=$(get_value "$STATE_FILE" "cpu_percent")
ram=$(get_value "$STATE_FILE" "ram_percent")
ram_used=$(get_value "$STATE_FILE" "ram_used_mb")
ram_total=$(get_value "$STATE_FILE" "ram_total_mb")
disk=$(get_value "$STATE_FILE" "disk_percent")
rx=$(get_value "$STATE_FILE" "rx_bytes")
tx=$(get_value "$STATE_FILE" "tx_bytes")

pet_mood="Not available"
pet_message="No PET status available."

if [ -f "$PET_FILE" ]; then
    pet_mood=$(get_value "$PET_FILE" "mood")
    pet_message=$(awk -F'"' '$2 == "message" { print $4; exit }' "$PET_FILE")
fi

security_status="Not available"
if [ -f "$SECURITY_FILE" ]; then
    security_status=$(cat "$SECURITY_FILE")
fi

{
    echo "<!DOCTYPE html>"
    echo '<html lang="en">'
    echo "<head>"
    echo '<meta charset="UTF-8">'
    echo '<meta name="viewport" content="width=device-width, initial-scale=1.0">'
    echo "<title>SysPet System Report</title>"
    echo "<style>"
    echo "body { font-family: Arial, sans-serif; background: #f4f6f8; color: #263238; padding: 25px; }"
    echo "main { max-width: 900px; margin: auto; }"
    echo "section { background: white; padding: 20px; margin: 20px 0; border-radius: 12px; }"
    echo "h1, h2 { color: #26734d; }"
    echo "table { width: 100%; border-collapse: collapse; }"
    echo "td, th { padding: 10px; border-bottom: 1px solid #ddd; text-align: left; }"
    echo "</style>"
    echo "</head>"
    echo "<body>"
    echo "<main>"
    echo "<h1>SysPet System Report 🐿️</h1>"
    echo "<p>Generated: $(date '+%Y-%m-%d %H:%M:%S')</p>"

    echo "<section>"
    echo "<h2>System Resources</h2>"
    echo "<table>"
    echo "<tr><th>Resource</th><th>Usage</th></tr>"
    echo "<tr><td>CPU</td><td>${cpu}%</td></tr>"
    echo "<tr><td>RAM</td><td>${ram}% (${ram_used} MB / ${ram_total} MB)</td></tr>"
    echo "<tr><td>Disk</td><td>${disk}%</td></tr>"
    echo "<tr><td>Network Received</td><td>${rx} bytes</td></tr>"
    echo "<tr><td>Network Sent</td><td>${tx} bytes</td></tr>"
    echo "</table>"
    echo "<p>Last measurement: $timestamp</p>"
    echo "</section>"

    echo "<section>"
    echo "<h2>BRAIN Predictions</h2>"

    if [ -f "$PREDICTION_FILE" ]; then
        awk -F'"' '
            /"cpu": \{/ { resource = "CPU" }
            /"ram": \{/ { resource = "RAM" }
            /"disk": \{/ { resource = "Disk" }
            /"predicted_30m"/ {
                prediction = $3
                gsub(/[:, ]/, "", prediction)
                print "<p>" resource " predicted usage in 30 minutes: " prediction "%</p>"
            }
            /"predicted_status"/ {
                print "<p>" resource " predicted status: " $4 "</p>"
            }
        ' "$PREDICTION_FILE"
    else
        echo "<p>Predictions are not available.</p>"
    fi

    echo "</section>"

    echo "<section>"
    echo "<h2>PET Status</h2>"
    echo "<p>Mood: $pet_mood</p>"
    echo "<p>$pet_message</p>"
    echo "</section>"

    echo "<section>"
    echo "<h2>GUARD DOG Security</h2>"
    echo "<p>Security status: $security_status</p>"
    echo "</section>"

    echo "<section>"
    echo "<h2>Recent Alerts</h2>"

    if [ -s "$ALERT_FILE" ]; then
        echo "<ul>"
        tail -n 10 "$ALERT_FILE" | while IFS= read -r line; do
            printf '<li>%s</li>\n' "$line"
        done
        echo "</ul>"
    else
        echo "<p>No alerts recorded.</p>"
    fi

    echo "</section>"

    echo "<section>"
    echo "<h2>Recent Monitoring History</h2>"

    if [ -f "$HISTORY_FILE" ]; then
        echo "<table>"
        echo "<tr><th>Timestamp</th><th>CPU</th><th>RAM</th><th>Disk</th></tr>"
        tail -n 10 "$HISTORY_FILE" | awk -F',' '
            NR > 1 {
                printf "<tr><td>%s</td><td>%s%%</td><td>%s%%</td><td>%s%%</td></tr>\n", $1, $2, $3, $6
            }
        '
        echo "</table>"
    else
        echo "<p>Monitoring history is not available.</p>"
    fi

    echo "</section>"
    echo "</main>"
    echo "</body>"
    echo "</html>"

} > "$REPORT_FILE"

echo "SysPet report generated successfully!"
echo "Report location: $REPORT_FILE"
