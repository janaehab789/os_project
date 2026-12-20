
#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$PROJECT_ROOT/config/config.conf"

HISTORY_FILE="$PROJECT_ROOT/$HISTORY_FILE"

EXPECTED_HEADER="timestamp,cpu_percent,ram_percent,ram_used_mb,ram_total_mb,disk_percent,rx_bytes,tx_bytes"

echo "Checking SysPet history..."

# Check whether the file exists
if [ ! -f "$HISTORY_FILE" ]; then
    echo "ERROR: History file does not exist."
    exit 1
fi

# Check whether the file is empty
if [ ! -s "$HISTORY_FILE" ]; then
    echo "ERROR: History file is empty."
    exit 1
fi

# Check the CSV header
ACTUAL_HEADER=$(head -n 1 "$HISTORY_FILE")

if [ "$ACTUAL_HEADER" != "$EXPECTED_HEADER" ]; then
    echo "ERROR: Incorrect CSV header."
    exit 1
fi

# Validate the number of fields in every data row
INVALID_ROWS=$(awk -F',' '
    NR > 1 && NF != 8 { count++ }
    END { print count+0 }
' "$HISTORY_FILE")

if [ "$INVALID_ROWS" -gt 0 ]; then
    echo "ERROR: Found $INVALID_ROWS invalid rows."
    exit 1
fi

# Count valid records
RECORDS=$(awk 'END { print NR-1 }' "$HISTORY_FILE")

echo "History validation successful!"
echo "Total records: $RECORDS"
