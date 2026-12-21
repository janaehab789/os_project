
#!/bin/bash

# ==========================================
# SysPet - Main Central Controller
# Phase 9
# ==========================================

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

CONFIG_FILE="$PROJECT_DIR/config/config.conf"
COLLECTOR_SCRIPT="$PROJECT_DIR/collector/collector.sh"
PID_FILE="$PROJECT_DIR/data/collector.pid"
LOG_FILE="$PROJECT_DIR/data/collector.log"

# Load project configuration
if [[ ! -f "$CONFIG_FILE" ]]; then
    echo "ERROR: Configuration file not found."
    exit 1
fi

source "$CONFIG_FILE"

# Create data directory if needed
mkdir -p "$PROJECT_DIR/data"

# Check whether the collector PID belongs to our collector
collector_is_running() {
    if [[ ! -f "$PID_FILE" ]]; then
        return 1
    fi

    local pid
    pid=$(cat "$PID_FILE")

    if [[ ! "$pid" =~ ^[0-9]+$ ]]; then
        return 1
    fi

    if kill -0 "$pid" 2>/dev/null; then
        local command_line
        command_line=$(ps -p "$pid" -o args= 2>/dev/null)

        if [[ "$command_line" == *"$COLLECTOR_SCRIPT"* ]]; then
            return 0
        fi
    fi

    return 1
}

# Start monitoring
start_monitoring() {
    echo "Starting SysPet..."

    if collector_is_running; then
        echo "SysPet collector is already running."
        return 0
    fi

    rm -f "$PID_FILE"

    if [[ ! -x "$COLLECTOR_SCRIPT" ]]; then
        echo "ERROR: Collector script is missing or not executable."
        return 1
    fi

    nohup bash "$COLLECTOR_SCRIPT" \
        >> "$LOG_FILE" 2>&1 < /dev/null &

    local pid=$!
    echo "$pid" > "$PID_FILE"

    sleep 1

    if collector_is_running; then
        echo "SysPet started successfully."
        echo "Collector PID: $pid"
    else
        echo "ERROR: Collector failed to start."
        rm -f "$PID_FILE"
        return 1
    fi
}

# Stop monitoring
stop_monitoring() {
    echo "Stopping SysPet..."

    if ! collector_is_running; then
        echo "SysPet collector is not running."
        rm -f "$PID_FILE"
        return 0
    fi

    local pid
    pid=$(cat "$PID_FILE")

    kill -TERM "$pid"

    for ((i=0; i<10; i++)); do
        if ! kill -0 "$pid" 2>/dev/null; then
            break
        fi
        sleep 1
    done

    if kill -0 "$pid" 2>/dev/null; then
        echo "WARNING: Collector has not stopped yet."
        return 1
    fi

    rm -f "$PID_FILE"
    echo "SysPet stopped successfully."
}

# Show system status
show_status() {
    echo "========== SysPet Status =========="

    if collector_is_running; then
        echo "Collector: RUNNING"
        echo "PID: $(cat "$PID_FILE")"
    else
        echo "Collector: STOPPED"
    fi

    for file in \
        data/current_state.json \
        data/predictions.json \
        data/pet_status.json \
        data/security_status.txt \
        data/history.csv
    do
        if [[ -f "$PROJECT_DIR/$file" ]]; then
            echo "$file: AVAILABLE"
        else
            echo "$file: NOT AVAILABLE"
        fi
    done

    echo "==================================="
}

# Run system checks
run_checks() {
    echo "Running SysPet checks..."

    local failed=0

    local scripts=(
        "collector/check_history.sh"
        "brain/brain.sh"
        "guard/guard.sh"
        "pet/pet.sh"
        "alerts/alerts.sh"
    )

    for script in "${scripts[@]}"; do
        echo
        echo "Running $script ..."

        if [[ -f "$PROJECT_DIR/$script" ]]; then
            if bash "$PROJECT_DIR/$script"; then
                echo "SUCCESS: $script"
            else
                echo "FAILED: $script"
                failed=1
            fi
        else
            echo "MISSING: $script"
            failed=1
        fi
    done

    if [[ "$failed" -eq 0 ]]; then
        echo
        echo "All checks completed successfully."
    else
        echo
        echo "Some checks failed. Review the messages above."
    fi

    return "$failed"
}

# Generate report
generate_report() {
    local report_script="$PROJECT_DIR/reports/generate_report.sh"

    echo "Generating SysPet report..."

    if [[ -f "$report_script" ]]; then
        bash "$report_script"
    else
        echo "ERROR: Report generator not found."
        return 1
    fi
}

# Main command menu
case "$1" in
    start)
        start_monitoring
        ;;
    stop)
        stop_monitoring
        ;;
    status)
        show_status
        ;;
    check)
        run_checks
        ;;
    report)
        generate_report
        ;;
    *)
        echo "SysPet - Central Controller"
        echo
        echo "Usage: ./main.sh {start|stop|status|check|report}"
        echo
        echo "Commands:"
        echo "  start   Start monitoring"
        echo "  stop    Stop monitoring"
        echo "  status  Show system status"
        echo "  check   Run system checks"
        echo "  report  Generate HTML report"
        exit 1
        ;;
esac

