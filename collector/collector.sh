
#!/bin/bash

# Find the project root regardless of where the script is executed
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$PROJECT_ROOT/config/config.conf"

HISTORY_FILE="$PROJECT_ROOT/$HISTORY_FILE"
STATE_FILE="$PROJECT_ROOT/$STATE_FILE"

mkdir -p "$(dirname "$HISTORY_FILE")"
mkdir -p "$(dirname "$STATE_FILE")"

# Create CSV header if the history file does not exist
if [ ! -f "$HISTORY_FILE" ]; then
    echo "timestamp,cpu_percent,ram_percent,ram_used_mb,ram_total_mb,disk_percent,rx_bytes,tx_bytes" > "$HISTORY_FILE"
fi

echo "SENSES monitoring started..."
echo "Monitoring interval: ${INTERVAL} seconds"
echo "Press CTRL+C to stop."
echo

while true; do

    timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    # Collect CPU
    cpu=$(bash "$PROJECT_ROOT/collector/cpu.sh")

    # Collect RAM
    read -r ram_percent ram_used ram_total < <(
        bash "$PROJECT_ROOT/collector/memory.sh"
    )

    # Collect disk
    disk=$(bash "$PROJECT_ROOT/collector/disk.sh" "$DISK_PATH")

    # Collect network
    read -r rx_bytes tx_bytes < <(
        bash "$PROJECT_ROOT/collector/network.sh"
    )

    # Save measurements to CSV
    echo "$timestamp,$cpu,$ram_percent,$ram_used,$ram_total,$disk,$rx_bytes,$tx_bytes" >> "$HISTORY_FILE"

    # Save latest measurements as JSON
    cat > "$STATE_FILE" <<EOF
{
    "timestamp": "$timestamp",
    "cpu_percent": $cpu,
    "ram_percent": $ram_percent,
    "ram_used_mb": $ram_used,
    "ram_total_mb": $ram_total,
    "disk_percent": $disk,
    "rx_bytes": $rx_bytes,
    "tx_bytes": $tx_bytes
}
EOF

    # Display current measurements
    echo "-----------------------------------"
    echo "Timestamp: $timestamp"
    echo "CPU Usage: $cpu%"
    echo "RAM Usage: $ram_percent% ($ram_used MB / $ram_total MB)"
    echo "Disk Usage: $disk%"
    echo "Network Received: $rx_bytes bytes"
    echo "Network Sent: $tx_bytes bytes"
    echo "-----------------------------------"

    sleep "$INTERVAL"

done
