# Automated Server Monitor

## Overview

Automated Server Monitor is a Bash-based system monitoring tool that collects essential server performance information and generates timestamped reports.

It helps administrators monitor system health, identify resource usage issues, and detect when CPU, memory, or disk usage reaches configured warning thresholds.

## Features

The script monitors five areas:

1. **System Uptime** – Displays how long the system has been running and its load averages.
2. **CPU Usage** – Calculates CPU usage and reports warnings when it reaches the configured threshold.
3. **Memory Usage** – Displays memory statistics and checks memory utilization.
4. **Disk Usage** – Checks filesystem usage and warns when disk utilization reaches the configured threshold.
5. **Top 5 Processes** – Lists the five processes consuming the most CPU.

### Additional Features

- Generates a separate report for each execution.
- Adds a timestamp to each report filename.
- Stores reports in a dedicated `reports/` directory.
- Uses Bash strict mode for improved error detection.
- Handles CPU monitoring errors without stopping the remaining monitoring checks.

## Requirements

- Linux operating system
- Bash
- `top`
- `free`
- `df`
- `ps`
- `awk`

## Project Structure

```text
server-monitoring-automation/
│
├── server-monitor.sh
│
└── reports/
    └── server-report-YYYY-MM-DD_HH-MM-SS.log
```

## Usage

### 1. Clone the repository

```bash
# Clone the DevOps learning repository.
git clone https://github.com/fatmakhaled-del/devops-journey.git

# Navigate to the server monitoring project.
cd devops-journey/phase-1/server-monitoring-automation
```

### 2. Make the script executable

```bash
# Grant execute permission to the monitoring script.
chmod +x server-monitor.sh
```

### 3. Run the monitoring script

```bash
# Execute the server monitoring script.
./server-monitor.sh
```

### 4. View the generated report

```bash
# Display the latest generated monitoring report.
cat "$(ls -t reports/server-report-*.log | head -n 1)"
```

## Warning Thresholds

The current script uses an 80% warning threshold for:

- CPU usage
- Memory usage
- Disk usage

These thresholds are currently defined inside the script.

## Report Output

Each execution generates a timestamped log file inside the `reports/` directory.

Example:

```text
reports/server-report-2026-12-11_19-10-20.log
```

The report contains system information, resource utilization, monitoring results, and the top five CPU-consuming processes.

## Project Status

**Completed:** Initial implementation and testing of the five monitoring sections.

**Environment:** Debian 13 running under WSL2.

## Learning Objectives

This project demonstrates practical use of:

- Bash scripting
- Variables and functions
- Conditional statements
- Command substitution
- Linux system monitoring commands
- Exit codes and error handling
- File and directory operations
- Log and report generation

