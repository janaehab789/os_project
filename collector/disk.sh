
#!/bin/bash

DISK_PATH="${1:-/}"

disk_usage=$(df -P "$DISK_PATH" | awk 'NR == 2 {
    gsub("%", "", $5)
    print $5
}')

echo "$disk_usage"
