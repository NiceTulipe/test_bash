#!/bin/bash

# Monitoring script for 'test' process
LOG_FILE="/var/log/monitoring.log"
MONITORING_URL="https://test.com/monitoring/test/api"
PROCESS_NAME="test"
PID_FILE="/var/run/monitoring_${PROCESS_NAME}.pid"

# Function to log messages with timestamp
log_message() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# Function to check if process is running
is_process_running() {
    pgrep -x "$PROCESS_NAME" > /dev/null 2>&1
}

# Function to check server connectivity (only when needed)
check_connectivity() {
    if ! curl -s --max-time 10 -I "$MONITORING_URL" > /dev/null 2>&1; then
        return 1
    fi
    return 0
}

# Function to send monitoring request
send_monitoring_request() {
    local response_code
    response_code=$(curl -s --max-time 30 -o /dev/null -w "%{http_code}" \
        -H "User-Agent: MonitoringScript/1.0" \
        -H "Content-Type: application/json" \
        "$MONITORING_URL")
    
    if [ "$response_code" -eq 200 ]; then
        return 0
    else
        log_message "ERROR: Monitoring server returned HTTP code $response_code for URL: $MONITORING_URL"
        return 1
    fi
}

# Function to handle multiple processes
get_process_pid() {
    local pids
    pids=($(pgrep -x "$PROCESS_NAME"))
    
    if [ ${#pids[@]} -eq 0 ]; then
        echo ""
        return 1
    fi
    
    # Log warning if multiple processes found
    if [ ${#pids[@]} -gt 1 ]; then
        log_message "WARNING: Multiple '$PROCESS_NAME' processes found: ${pids[*]}"
    fi
    
    echo "${pids[0]}"
    return 0
}

# Main execution function
main() {
    # Check if process is running
    if is_process_running; then
        # Get current PID (handles multiple processes)
        current_pid=$(get_process_pid)
        if [ -z "$current_pid" ]; then
            exit 0
        fi
        
        # Check if process was restarted
        if [ -f "$PID_FILE" ]; then
            previous_pid=$(cat "$PID_FILE")
            if [ "$current_pid" -ne "$previous_pid" ] 2>/dev/null; then
                log_message "INFO: Process '$PROCESS_NAME' was restarted. Old PID: $previous_pid, New PID: $current_pid"
            fi
        else
            # First run with process running
            log_message "INFO: Process '$PROCESS_NAME' is running with PID: $current_pid"
        fi
        
        # Save current PID
        echo "$current_pid" > "$PID_FILE"
        
        # Check server connectivity before sending request
        if ! check_connectivity; then
            log_message "ERROR: Monitoring server is not accessible - connection failed"
            exit 1
        fi
        
        # Send monitoring request
        send_monitoring_request
        
    else
        # Process is not running
        if [ -f "$PID_FILE" ]; then
            log_message "INFO: Process '$PROCESS_NAME' is not running"
            rm -f "$PID_FILE"
        fi
        # Do nothing if process is not running (as per requirement)
        exit 0
    fi
}

# Run main function with error handling
main "$@"
exit $?