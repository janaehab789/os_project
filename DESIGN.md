# SysPet — System Design

## 1. Architecture Overview

SysPet is divided into independent Bash modules.
Each module performs a specific task and shares
information through files in the data directory.

## 2. System Modules

### SENSES — Data Collection
Collects:
- CPU usage
- RAM usage
- Disk usage
- Network traffic

Stores measurements in history.csv and
current_state.json.

### BRAIN — Analysis
Reads historical measurements and analyzes
resource usage trends.

Generates predictions.json.

### GUARD DOG — Security
Performs:
- Failed login checks
- Listening port checks
- Process resource checks
- File integrity checks

Saves the security status.

### PET — System Health Representation
Reads current metrics, predictions, and security
status to determine the system's mood.

Generates pet_status.json.

### ALERTS
Checks resource thresholds, predictions,
and security status.

Stores alerts in alerts.log.

### REPORTS
Generates an HTML report containing system
measurements, predictions, alerts, and status.

### WEB DASHBOARD
Uses HTML, CSS, and JavaScript to display
system information through Apache.

## 3. Data Flow

1. SENSES collects system measurements.
2. BRAIN analyzes historical measurements.
3. GUARD DOG performs security checks.
4. PET determines the system mood.
5. ALERTS records detected warnings.
6. REPORTS generates an HTML report.
7. The dashboard displays available system data.

## 4. Data Storage

The data directory stores:
- history.csv
- current_state.json
- predictions.json
- pet_status.json
- security_status.txt
- alerts.log
- integrity.sha256

## 5. Technologies

- Bash
- AWK
- Linux system files and commands
- HTML
- CSS
- JavaScript
- Apache HTTP Server
