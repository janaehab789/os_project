
BEGIN {
    FS = ","
    window = 50
}

# Skip CSV header
NR == 1 {
    next
}

# Read measurements
{
    count++

    cpu[count] = $2 + 0
    ram[count] = $3 + 0
    disk[count] = $6 + 0
}

END {
    if (count < 2) {
        print "{\"status\":\"insufficient_data\",\"message\":\"At least two measurements are required.\"}"
        exit
    }

    # Select latest 50 records
    start = count - window + 1

    if (start < 1) {
        start = 1
    }

    n = count - start + 1

    # Start JSON object
    printf "{\n"

    analyze(cpu, start, count, n, "cpu")

    printf ",\n"

    analyze(ram, start, count, n, "ram")

    printf ",\n"

    analyze(disk, start, count, n, "disk")

    # Close JSON object
    printf "\n}\n"
}

function analyze(values, start, finish, n, name,
                 i, x, y, sum_x, sum_y, sum_xy, sum_x2,
                 avg, slope, current, prediction,
                 slope_per_minute, trend, status) {

    sum_x = 0
    sum_y = 0
    sum_xy = 0
    sum_x2 = 0

    # Calculate averages and regression values
    for (i = start; i <= finish; i++) {

        x = i - start
        y = values[i]

        sum_x += x
        sum_y += y
        sum_xy += x * y
        sum_x2 += x * x
    }

    avg = sum_y / n

    # Calculate regression slope
    denominator = n * sum_x2 - sum_x * sum_x

    if (denominator != 0) {
        slope = (n * sum_xy - sum_x * sum_y) / denominator
    } else {
        slope = 0
    }

    current = values[finish]

    # Convert slope to percentage points per minute
    slope_per_minute = slope * 60 / sample_seconds

    # Predict usage 30 minutes ahead
    prediction = current + slope * (horizon_seconds / sample_seconds)

    # Determine trend
    if (slope_per_minute > 0.1) {
        trend = "increasing"
    } else if (slope_per_minute < -0.1) {
        trend = "decreasing"
    } else {
        trend = "stable"
    }

    # Determine predicted status
    if (prediction >= 90) {
        status = "critical"
    } else if (prediction >= 80) {
        status = "warning"
    } else {
        status = "normal"
    }

    # Output JSON
    printf "\"%s\": {\n", name
    printf "    \"current\": %.2f,\n", current
    printf "    \"moving_average\": %.2f,\n", avg
    printf "    \"trend\": \"%s\",\n", trend
    printf "    \"slope_per_minute\": %.4f,\n", slope_per_minute
    printf "    \"predicted_30m\": %.2f,\n", prediction
    printf "    \"predicted_status\": \"%s\"\n", status
    printf "}"
}
