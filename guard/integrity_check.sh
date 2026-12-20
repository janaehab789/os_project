#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$PROJECT_ROOT/config/config.conf"

INTEGRITY_FILE="$PROJECT_ROOT/$INTEGRITY_FILE"

cd "$PROJECT_ROOT" || exit 1

echo "Checking SysPet file integrity..."

# Generate hashes for project code and configuration files.
generate_hashes() {
    find collector brain guard pet web config \
        -type f ! -name "*.sha256" -print0 |
        sort -z |
        xargs -0 -r sha256sum
}

# First run: create the baseline.
if [ ! -f "$INTEGRITY_FILE" ]; then
    mkdir -p "$(dirname "$INTEGRITY_FILE")"
    generate_hashes > "$INTEGRITY_FILE"

    echo "Integrity baseline created successfully."
    echo "Run this check again to detect future changes."
    exit 0
fi

TEMP_FILE=$(mktemp)

generate_hashes > "$TEMP_FILE"

if diff -u "$INTEGRITY_FILE" "$TEMP_FILE"; then
    echo "File integrity check passed."
    rm -f "$TEMP_FILE"
    exit 0
else
    echo "ALERT: Changes detected in SysPet files!"
    echo "Review the differences above."
    rm -f "$TEMP_FILE"
    exit 1
fi
