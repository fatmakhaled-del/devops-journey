#!/usr/bin/env bash

# Enable strict mode to detect errors and undefined variables.
set -euo pipefail

# Define the directory where monitoring reports will be stored.
REPORT_DIR="$HOME/devops-journey/phase-1/server-monitoring-automation/reports"

# Create the report directory if it does not already exist.
mkdir -p "$REPORT_DIR"

# Generate a timestamp for the report filename.
TIMESTAMP="$(date '+%Y-%m-%d_%H-%M-%S')"

# Define the complete report file path.
REPORT_FILE="$REPORT_DIR/server-report-$TIMESTAMP.log"

check_disk_usage() {
  # Get the filesystem mount point from the first argument.
  local mount_point="${1:-/}"

  # Get the warning threshold from the second argument.
  local threshold="${2:-80}"

  # Declare a variable to store disk usage.
  local disk_usage

  # Extract the actual disk usage percentage.
  disk_usage=$(df -h "$mount_point" | awk 'NR==2 {gsub(/%/, "", $5); print $5}')

  # Check whether disk usage reached or exceeded the threshold.
  if [ "$disk_usage" -ge "$threshold" ]; then
    # Append a warning to the report.
    echo "Warning: disk usage on ${mount_point} is ${disk_usage}%, exceeding the ${threshold}% threshold." >> "$REPORT_FILE"
  else
    # Append a healthy status to the report.
    echo "Disk usage on ${mount_point} is healthy (${disk_usage}%)." >> "$REPORT_FILE"
  fi
}

check_memory_usage() {
  # Get the warning threshold from the first argument (default: 80%).
  local threshold="${1:-80}"

  # Declare a variable to store memory usage.
  local mem_usage

  # Calculate used memory percentage from total and available memory in MiB.
  mem_usage=$(free -m | awk '/^Mem:/ {
    total = $2
    avail = $7
    if (total > 0) {
      printf "%.0f", ((total - avail) / total) * 100
    } else {
      print 0
    }
  }')

  # Check whether memory usage reached or exceeded the threshold.
  if [ "$mem_usage" -ge "$threshold" ]; then
    # Append a warning to the report.
    echo "Warning: memory usage is ${mem_usage}%, exceeding the ${threshold}% threshold." >> "$REPORT_FILE"
  else
    # Append a healthy status to the report.
    echo "Memory usage is healthy (${mem_usage}%)." >> "$REPORT_FILE"
  fi
}

check_cpu_usage() {
  # Get the warning threshold from the first argument (default: 80%).
  local threshold="${1:-80}"

  # Declare a variable to store CPU usage.
  local cpu_usage

  # Try to retrieve CPU usage while safely handling command failures under strict mode.
  if cpu_usage=$(top -bn1 | awk -F',' '/Cpu\(s\)/ {
    gsub(/[^0-9.]/, "", $4)
    printf "%.0f", 100 - $4
  }'); then

    # Check whether the command succeeded but returned no CPU data.
    if [[ -z "$cpu_usage" ]]; then
      # Report that CPU usage could not be retrieved.
      echo "Error: unable to retrieve CPU usage." >> "$REPORT_FILE"

      # Return failure to the caller.
      return 1
    fi

  else
    # Report that the CPU extraction command failed.
    echo "Error: failed to execute CPU usage check." >> "$REPORT_FILE"

    # Return failure to the caller.
    return 1
  fi

  # Check whether CPU usage reached or exceeded the threshold.
  if [ "$cpu_usage" -ge "$threshold" ]; then
    # Record a warning when CPU usage reaches or exceeds the threshold.
    echo "Warning: CPU usage is ${cpu_usage}%, exceeding the ${threshold}% threshold." >> "$REPORT_FILE"
  else
    # Record a healthy status when CPU usage is below the threshold.
    echo "CPU usage is healthy (${cpu_usage}%)." >> "$REPORT_FILE"
  fi
}

# Write the report header.
echo "========================================" >> "$REPORT_FILE"
echo "       SERVER MONITORING REPORT" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"

# Record the date and time of report generation.
echo "Generated: $(date)" >> "$REPORT_FILE"

# Record system uptime.
echo -e "\n1. SYSTEM UPTIME" >> "$REPORT_FILE"
uptime >> "$REPORT_FILE"

# Record the CPU usage section heading.
echo -e "\n2. CPU USAGE" >> "$REPORT_FILE"

# Record raw CPU statistics without stopping the report if collection fails.
if ! top -bn1 | grep -m1 "Cpu(s)" >> "$REPORT_FILE"; then
  # Record that raw CPU statistics could not be collected.
  echo "Warning: unable to collect raw CPU statistics." >> "$REPORT_FILE"
fi

# Check CPU usage and continue the report if CPU monitoring fails.
if ! check_cpu_usage 80; then
  # Record that CPU monitoring failed but allow other checks to continue.
  echo "CPU monitoring encountered an error; continuing with other checks." >> "$REPORT_FILE"
fi

# Record the memory usage section heading.
echo -e "\n3. MEMORY USAGE" >> "$REPORT_FILE"

# Record detailed memory statistics.
free -h >> "$REPORT_FILE"

# Check memory usage against the 80% warning threshold.
check_memory_usage 80

# Record the disk usage section heading.
echo -e "\n4. DISK USAGE" >> "$REPORT_FILE"

# Record root filesystem disk statistics.
df -h / >> "$REPORT_FILE"

# Check root filesystem disk usage against the 80% warning threshold.
check_disk_usage "/" 80

# Record the top five processes using the most CPU.
echo -e "\n5. TOP 5 PROCESSES BY CPU" >> "$REPORT_FILE"

# Display the five processes with the highest CPU usage.
ps -eo pid,comm,%cpu,%mem --sort=-%cpu | head -n 6 >> "$REPORT_FILE"

# Write the report footer.
echo -e "\n========================================" >> "$REPORT_FILE"
echo "       REPORT COMPLETED" >> "$REPORT_FILE"
echo "========================================" >> "$REPORT_FILE"

# Display the location of the generated report.
echo "Monitoring report saved: $REPORT_FILE"
