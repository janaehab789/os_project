#!/bin/bash

FAILED_LOGIN_LIMIT="${FAILED_LOGIN_LIMIT:-5}"

echo "Checking failed login attempts..."

LOG_FILE=""

if [ -r /var/log/auth.log ]; then
    LOG_FILE="/var/log/auth.log"
elif [ -r /var/log/secure ]; then
    LOG_FILE="/var/log/secure"
fi

if [ -n "$LOG_FILE" ]; then
    failed_attempts=$(grep -c "Failed password" "$LOG_FILE" 2>/dev/null)
else
    failed_attempts=0
    echo "WARNING: Authentication log unavailable or permission denied."
    echo "Try running SysPet with sudo if you want to check system login logs."
    exit 2
fi

echo "Failed login attempts found: $failed_attempts"

if [ "$failed_attempts" -ge "$FAILED_LOGIN_LIMIT" ]; then
    echo "ALERT: High number of failed login attempts!"
    exit 1
else
    echo "Login activity is normal."
    exit 0
fi

