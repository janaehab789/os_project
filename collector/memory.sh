
#!/bin/bash

read -r total available < <(
    awk '
        /^MemTotal:/ { total = $2 }
        /^MemAvailable:/ { available = $2 }
        END { print total, available }
    ' /proc/meminfo
)

used=$((total - available))

usage=$(awk -v used="$used" -v total="$total" \
    'BEGIN { printf "%.2f", used * 100 / total }')

used_mb=$((used / 1024))
total_mb=$((total / 1024))

echo "$usage $used_mb $total_mb"
