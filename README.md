# SysPet — Intelligent System Monitoring

## 1. Project Overview

SysPet is a Linux system monitoring and security project
developed using Bash shell scripting.

It monitors system resources, analyzes collected data,
checks security conditions, and displays system status
through a web dashboard.

## 2. Project Modules

- SENSES: Collects CPU, RAM, disk, and network information.
- BRAIN: Analyzes historical measurements and predicts trends.
- GUARD DOG: Performs security and integrity checks.
- PET: Represents system health through different moods.
- ALERTS: Detects resource and security warnings.
- REPORTS: Generates an HTML system report.
- WEB DASHBOARD: Displays current system information.
- CONTROL SCRIPTS: Provide start, stop, status, check,
  and report commands.

## 3. Technologies

- Linux
- Bash
- AWK
- HTML
- CSS
- JavaScript
- Apache

## 4. Project Structure

- collector/
- brain/
- guard/
- pet/
- alerts/
- reports/
- web/
- config/
- data/

## 5. Configuration

Project settings are stored in:

config/config.conf

## 6. Running the Project

The main control script supports:

- start
- stop
- status
- check
- report

Use:

./main.sh

to display the available commands.

## 7. Dashboard

The web dashboard is available locally at:

http://localhost/syspet/

The generated HTML report is available at:

http://localhost/syspet/system_report.html

## 8. Data Storage

Collected measurements, predictions, alerts,
and system status are stored in the data/ directory.

## 9. Project Purpose

The goal of SysPet is to combine system monitoring,
basic security checks, resource analysis, and a
user-friendly dashboard in one Linux project.
