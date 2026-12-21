#!/bin/bash

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

source "$PROJECT_ROOT/config/config.conf"

echo "======================================"
echo "          SYSPET GUARD DOG"
echo "======================================"

alerts=0
errors=0

run_check() {
    check_name="$1"
    check_script="$2"

    echo
    echo "---------- $check_name ----------"

    bash "$PROJECT_ROOT/guard/$check_script"
    result=$?

    if [ "$result" -eq 1 ]; then
        alerts=$((alerts + 1))
    elif [ "$result" -ne 0 ]; then
        errors=$((errors + 1))
    fi
}

run_check "LOGIN ACTIVITY" "login_check.sh"
run_check "OPEN PORTS" "port_check.sh"
run_check "PROCESS MONITORING" "process_check.sh"
run_check "FILE INTEGRITY" "integrity_check.sh"

echo
echo "======================================"
echo
echo "======================================"
echo "           SECURITY SUMMARY"
echo "======================================"
echo "Alerts: $alerts"
echo "Checks with errors: $errors"

mkdir -p "$PROJECT_ROOT/data"

if [ "$alerts" -gt 0 ]; then
    security_status="alert"
    echo "GUARD DOG STATUS: ALERT"
elif [ "$errors" -gt 0 ]; then
    security_status="incomplete"
    echo "GUARD DOG STATUS: INCOMPLETE"
else
    security_status="normal"
    echo "GUARD DOG STATUS: NORMAL"
fi

echo "$security_status" > "$PROJECT_ROOT/data/security_status.txt"

echo "Security status saved."
echo "======================================"
