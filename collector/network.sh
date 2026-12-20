
#!/bin/bash

interface="${1:-}"

awk -v interface="$interface" '
    NR > 2 {
        gsub(":", "", $1)

        if (interface == "" || $1 == interface) {
            rx += $2
            tx += $10
        }
    }

    END {
        printf "%.0f %.0f\n", rx, tx
    }
' /proc/net/dev
