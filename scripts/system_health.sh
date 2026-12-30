#!/bin/bash
# Checks CPU, memory, disk and running processes of a Linux system.
# Prints an alert and saves it in a log file if a limit is crossed.

CPU_LIMIT=80
MEMORY_LIMIT=80
DISK_LIMIT=80
PROCESS_LIMIT=500
LOG_FILE="system_health.log"

# name, current value, limit
check_limit() {
    if [ "$2" -gt "$3" ]; then
        echo "$(date '+%Y-%m-%d %H:%M:%S') ALERT: $1 is $2 (limit is $3)" | tee -a "$LOG_FILE"
    else
        echo "OK: $1 is $2"
    fi
}

# column 15 of vmstat is the idle CPU, so usage = 100 - idle
cpu_idle=$(vmstat 1 2 | tail -1 | awk '{print $15}')
cpu=$((100 - cpu_idle))

# used memory / total memory * 100
memory=$(free | awk '/Mem:/ {printf "%d", $3 / $2 * 100}')

# disk usage of the root partition
disk=$(df -P / | tail -1 | awk '{print $5}' | tr -d '%')

# number of running processes
processes=$(ps -e --no-headers | wc -l)

echo "System health report"
check_limit "CPU usage %" "$cpu" "$CPU_LIMIT"
check_limit "Memory usage %" "$memory" "$MEMORY_LIMIT"
check_limit "Disk usage %" "$disk" "$DISK_LIMIT"
check_limit "Process count" "$processes" "$PROCESS_LIMIT"
