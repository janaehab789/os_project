
#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$PROJECT_ROOT/config/config.conf"

HISTORY_FILE="$PROJECT_ROOT/$HISTORY_FILE"
PREDICTION_FILE="$PROJECT_ROOT/data/predictions.json"

# Check that history exists
if [ ! -f "$HISTORY_FILE" ]; then
    echo "ERROR: History file not found."
    exit 1
fi

# Check that history contains measurements
if [ "$(wc -l < "$HISTORY_FILE")" -lt 3 ]; then
    echo "ERROR: Not enough historical data."
    echo "Run SENSES for at least two measurement cycles."
    exit 1
fi

# Create the output directory
mkdir -p "$(dirname "$PREDICTION_FILE")"

# The collector takes approximately INTERVAL + 1 seconds
SAMPLE_SECONDS=$((INTERVAL + 1))

# Predict 30 minutes ahead
HORIZON_SECONDS=1800

# Run AWK analysis and save JSON output
awk \
    -v sample_seconds="$SAMPLE_SECONDS" \
    -v horizon_seconds="$HORIZON_SECONDS" \
    -f "$PROJECT_ROOT/brain/prediction.awk" \
    "$HISTORY_FILE" > "$PREDICTION_FILE"

if [ $? -ne 0 ]; then
    echo "ERROR: Brain analysis failed."
    exit 1
fi

echo "=================================="
echo "       SYSPET BRAIN ANALYSIS"
echo "=================================="

cat "$PREDICTION_FILE"

echo
echo "=================================="
echo "Analysis saved to: $PREDICTION_FILE"
