#!/usr/bin/env bash

# ==============================================================================
# Script Name: sys_analyzer.sh
# Description: Advanced System Health & Log Analyzer for lecture demonstration.
# ==============================================================================

set -euo pipefail
IFS=$'\n\t'

declare -r LOG_FILE="/tmp/sys_analyzer.log"

declare -A ERROR_COUNTS
ERROR_COUNTS[ERROR]=0
ERROR_COUNTS[WARNING]=0
ERROR_COUNTS[CRITICAL]=0

cleanup() {
    echo -e "\n[!] Script interrupted. Cleaning up temporary states..."
    rm -f "$LOG_FILE"
    exit 1
}
trap cleanup SIGINT SIGTERM

log_message() {
    local level="$1"
    local message="$2"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] [${level}] - ${message}" | tee -a "$LOG_FILE"
}

generate_mock_logs() {
    log_message "INFO" "Generating live mock log data for analysis..."
    cat << 'EOF' > "$LOG_FILE"
2026-06-04 12:00:01 [ERROR] Database connection timeout on port 5432
2026-06-04 12:00:15 [WARNING] CPU utilization exceeded 80%
2026-06-04 12:01:40 [ERROR] Out of Memory (OOM) killer invoked for PID 4512
2026-06-04 12:02:10 [INFO] User admin logged in successfully
2026-06-04 12:03:55 [ERROR] Database connection timeout on port 5432
2026-06-04 12:04:12 [CRITICAL] Filesystem /dev/sda1 reached 95% capacity
EOF
}

analyze_logs() {
    log_message "INFO" "Starting Log Analysis Pipeline..."
    if [[ ! -f "$LOG_FILE" ]]; then
        log_message "ERROR" "Log file not found!"
        return 1
    fi

    while read -r line; do
        if [[ "$line" =~ \[(ERROR|WARNING|CRITICAL)\] ]]; then
            local match="${BASH_REMATCH[1]}"
            ((ERROR_COUNTS[$match]++)) || true
        fi
    done < <(cat "$LOG_FILE")
}

display_report() {
    echo -e "\n=================================================="
    echo -e "         ADVANCED SHELL ANALYSIS REPORT           "
    echo -e "=================================================="
    
    for key in "${!ERROR_COUNTS[@]}"; do
        if [ "${ERROR_COUNTS[$key]}" -gt 0 ]; then
            echo -e "Severity: \033[1;31m${key}\033[0m -> Occurrences: ${ERROR_COUNTS[$key]}"
        fi
    done
    echo -e "==================================================\n"
}

main() {
    generate_mock_logs
    analyze_logs
    display_report
    log_message "INFO" "Analysis complete. Cleaning up."
    rm -f "$LOG_FILE"
}

main "$@"