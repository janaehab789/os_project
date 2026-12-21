const API_URL = "/syspet-api/get_data.sh";

function displayValue(value, suffix = "") {
    const number = Number(value);

    if (value === undefined || value === null || value === "" ||
        !Number.isFinite(number)) {
        return "--";
    }

    return number.toFixed(2) + suffix;
}

function updatePrediction(resource, data) {
    const prediction = data?.[resource];

    document.getElementById(`${resource}-prediction`).textContent =
        prediction ? displayValue(prediction.predicted_30m, "%") : "--";

    document.getElementById(`${resource}-trend`).textContent =
        prediction
            ? `Trend: ${prediction.trend} | Status: ${prediction.predicted_status}`
            : "Prediction unavailable";
}

async function updateDashboard() {
    const connection = document.getElementById("connection-status");

    try {
        const response = await fetch(API_URL, { cache: "no-store" });

        if (!response.ok) {
            throw new Error(`HTTP error: ${response.status}`);
        }

        const data = await response.json();

        const system = data.system || {};
        const pet = data.pet || {};
        const predictions = data.predictions || {};

        document.getElementById("cpu").textContent =
            displayValue(system.cpu_percent, "%");

        document.getElementById("ram").textContent =
            displayValue(system.ram_percent, "%");

        document.getElementById("ram-details").textContent =
            system.ram_used_mb !== undefined
                ? `${system.ram_used_mb} MB / ${system.ram_total_mb} MB`
                : "";

        document.getElementById("disk").textContent =
            displayValue(system.disk_percent, "%");

        document.getElementById("network-rx").textContent =
            system.rx_bytes !== undefined
                ? Number(system.rx_bytes).toLocaleString()
                : "--";

        document.getElementById("network-tx").textContent =
            system.tx_bytes !== undefined
                ? Number(system.tx_bytes).toLocaleString()
                : "--";

        document.getElementById("pet-emoji").textContent =
            pet.emoji || "🐿️";

        document.getElementById("pet-mood").textContent =
            pet.mood || "Waiting for data...";

        document.getElementById("pet-message").textContent =
            pet.message || "The squirrel is waiting for its first update.";

        updatePrediction("cpu", predictions);
        updatePrediction("ram", predictions);
        updatePrediction("disk", predictions);

        document.getElementById("last-update").textContent =
            system.timestamp || "Not available";

        connection.textContent = "Connected";
        connection.style.background = "#e8f5e9";
        connection.style.color = "#26734d";

    } catch (error) {
        console.error("Dashboard update failed:", error);

        connection.textContent = "Connection error";
        connection.style.background = "#ffebee";
        connection.style.color = "#c62828";
    }
}

updateDashboard();

// Refresh dashboard every 5 seconds.
setInterval(updateDashboard, 5000);
