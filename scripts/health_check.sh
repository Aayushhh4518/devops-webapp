#!/usr/bin/env bash
set -euo pipefail

# Configurable thresholds (%)
DISK_THRESHOLD=75
MEM_THRESHOLD=80
CPU_THRESHOLD=80
HEALTH_URL="http://127.0.0.1/health"
LOG_FILE="/var/log/webapp/health_check.log"

mkdir -p "$(dirname "$LOG_FILE")"
TIMESTAMP="$(date '+%Y-%m-%d %H:%M:%S')"

log_msg() {
    local level="$1"
    local message="$2"
    echo "[$TIMESTAMP] [$level] $message" | tee -a "$LOG_FILE"
}

# 1. Disk usage (%)
DISK_USAGE=$(df -h / | awk 'NR==2 {gsub("%",""); print $5}')
if (( DISK_USAGE >= DISK_THRESHOLD )); then
    log_msg "WARN" "Disk usage is high: ${DISK_USAGE}% (threshold: ${DISK_THRESHOLD}%)"
else
    log_msg "OK" "Disk usage: ${DISK_USAGE}%"
fi

# 2. Memory usage (%)
MEM_USAGE=$(free | awk '/Mem:/ {printf "%.0f", ($3/$2)*100}')
if (( MEM_USAGE >= MEM_THRESHOLD )); then
    log_msg "WARN" "Memory usage is high: ${MEM_USAGE}% (threshold: ${MEM_THRESHOLD}%)"
else
    log_msg "OK" "Memory usage: ${MEM_USAGE}%"
fi

# 3. CPU usage (%)
CPU_USAGE=$(top -bn1 | grep "Cpu(s)" | awk '{print int(100 - $8)}')
if (( CPU_USAGE >= CPU_THRESHOLD )); then
    log_msg "WARN" "CPU usage is high: ${CPU_USAGE}% (threshold: ${CPU_THRESHOLD}%)"
else
    log_msg "OK" "CPU usage: ${CPU_USAGE}%"
fi

# 4. App /health endpoint check
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time 5 "$HEALTH_URL" || echo "000")
if [[ "$HTTP_CODE" -eq 200 ]]; then
    log_msg "OK" "App health check passed (HTTP $HTTP_CODE from $HEALTH_URL)"
else
    log_msg "WARN" "App health check FAILED (HTTP $HTTP_CODE from $HEALTH_URL)"
fi
