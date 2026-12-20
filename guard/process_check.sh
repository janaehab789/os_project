#!/bin/bash

CPU_WARNING_LIMIT="${CPU_WARNING_LIMIT:-80}"
RAM_WARNING_LIMIT="${RAM_WARNING_LIMIT:-80}"

echo "Checking processes..."

ps -eo pid,comm,%cpu,%mem --sort=-%cpu | awk \
    -v cpu_limit="$CPU_WARNING_LIMIT" \
    -v ram_limit="$RAM_WARNING_LIMIT" '
    NR == 1 {
        print
        next
    }

    {
        print

        if ($3 + 0 >= cpu_limit || $4 + 0 >= ram_limit) {
            alert = 1
            printf "WARNING: Process %s (PID %s) is using CPU %s%% and RAM %s%%\n",
                   $2, $1, $3, $4
        }
    }

    END {
        if (!alert) {
            print "No processes exceeded the configured limits."
        }
    }
'
