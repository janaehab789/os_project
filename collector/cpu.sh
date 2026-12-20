
#!/bin/bash

# Read the CPU counters from /proc/stat
read_cpu() {
    awk '/^cpu / {
        idle = $5 + $6
        total = 0

        for (i = 2; i <= NF; i++) {
            total += $i
        }

        print total, idle
    }' /proc/stat
}

read total1 idle1 < <(read_cpu)
sleep 1
read total2 idle2 < <(read_cpu)

total_diff=$((total2 - total1))
idle_diff=$((idle2 - idle1))

if [ "$total_diff" -gt 0 ]; then
    cpu_usage=$(awk -v total="$total_diff" -v idle="$idle_diff" \
        'BEGIN { printf "%.2f", (total - idle) * 100 / total }')
else
    cpu_usage="0.00"
fi

echo "$cpu_usage"
