#!/bin/bash
# please-monitor — Monitoring and Health Check Tool
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Configuration
MONITOR_DIR="${PLEASE_MONITOR_DIR:-$HOME/.config/please/monitor}"
MONITOR_LOG="$MONITOR_DIR/monitor.log"
HEALTH_FILE="$MONITOR_DIR/health.json"
ALERT_FILE="$MONITOR_DIR/alerts.json"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }

# Initialize monitoring
init_monitor() {
    print_info "Initializing please monitoring..."
    
    # Create monitor directory
    mkdir -p "$MONITOR_DIR"
    
    # Create health file if it doesn't exist
    if [[ ! -f "$HEALTH_FILE" ]]; then
        cat > "$HEALTH_FILE" << 'EOF'
{
  "version": "1.0.0",
  "created": "$(date -Iseconds)",
  "status": "healthy",
  "last_check": "$(date -Iseconds)",
  "checks": {
    "please_script": {
      "status": "unknown",
      "last_check": null,
      "message": "Not checked yet"
    },
    "install_script": {
      "status": "unknown",
      "last_check": null,
      "message": "Not checked yet"
    },
    "uninstall_script": {
      "status": "unknown",
      "last_check": null,
      "message": "Not checked yet"
    },
    "test_suite": {
      "status": "unknown",
      "last_check": null,
      "message": "Not checked yet"
    },
    "configuration": {
      "status": "unknown",
      "last_check": null,
      "message": "Not checked yet"
    },
    "dependencies": {
      "status": "unknown",
      "last_check": null,
      "message": "Not checked yet"
    }
  },
  "alerts": [],
  "uptime": 0,
  "total_checks": 0,
  "successful_checks": 0,
  "failed_checks": 0
}
EOF
        print_success "Health file created: $HEALTH_FILE"
    else
        print_warning "Health file already exists: $HEALTH_FILE"
    fi
    
    # Create alerts file if it doesn't exist
    if [[ ! -f "$ALERT_FILE" ]]; then
        cat > "$ALERT_FILE" << 'EOF'
{
  "version": "1.0.0",
  "created": "$(date -Iseconds)",
  "alerts": [],
  "total_alerts": 0,
  "critical_alerts": 0,
  "warning_alerts": 0,
  "info_alerts": 0
}
EOF
        print_success "Alerts file created: $ALERT_FILE"
    else
        print_warning "Alerts file already exists: $ALERT_FILE"
    fi
    
    print_success "Monitoring initialized successfully"
}

# Check please script
check_please_script() {
    local script_path="${1:-$(which please 2>/dev/null || echo "$HOME/.local/bin/please")}"
    
    if [[ ! -f "$script_path" ]]; then
        echo "CRITICAL: please script not found at $script_path"
        return 1
    fi
    
    if [[ ! -x "$script_path" ]]; then
        echo "WARNING: please script not executable at $script_path"
        return 1
    fi
    
    # Test basic functionality
    if ! "$script_path" --version >/dev/null 2>&1; then
        echo "ERROR: please script version check failed"
        return 1
    fi
    
    if ! "$script_path" --help >/dev/null 2>&1; then
        echo "ERROR: please script help check failed"
        return 1
    fi
    
    echo "OK: please script is working correctly"
    return 0
}

# Check install script
check_install_script() {
    local script_path="${1:-./install.sh}"
    
    if [[ ! -f "$script_path" ]]; then
        echo "CRITICAL: install script not found at $script_path"
        return 1
    fi
    
    if [[ ! -x "$script_path" ]]; then
        echo "WARNING: install script not executable at $script_path"
        return 1
    fi
    
    # Test help functionality
    if ! "$script_path" --help >/dev/null 2>&1; then
        echo "ERROR: install script help check failed"
        return 1
    fi
    
    echo "OK: install script is working correctly"
    return 0
}

# Check uninstall script
check_uninstall_script() {
    local script_path="${1:-./uninstall.sh}"
    
    if [[ ! -f "$script_path" ]]; then
        echo "CRITICAL: uninstall script not found at $script_path"
        return 1
    fi
    
    if [[ ! -x "$script_path" ]]; then
        echo "WARNING: uninstall script not executable at $script_path"
        return 1
    fi
    
    # Test help functionality
    if ! "$script_path" --help >/dev/null 2>&1; then
        echo "ERROR: uninstall script help check failed"
        return 1
    fi
    
    echo "OK: uninstall script is working correctly"
    return 0
}

# Check test suite
check_test_suite() {
    local test_dir="${1:-./tests}"
    
    if [[ ! -d "$test_dir" ]]; then
        echo "CRITICAL: test directory not found at $test_dir"
        return 1
    fi
    
    local test_files=("test_please.sh" "test_install.sh" "run_tests.sh")
    for test_file in "${test_files[@]}"; do
        local test_path="$test_dir/$test_file"
        if [[ ! -f "$test_path" ]]; then
            echo "ERROR: test file not found: $test_path"
            return 1
        fi
        
        if [[ ! -x "$test_path" ]]; then
            echo "WARNING: test file not executable: $test_path"
            return 1
        fi
    done
    
    echo "OK: test suite is available and executable"
    return 0
}

# Check configuration
check_configuration() {
    local config_file="${1:-$HOME/.config/please/config}"
    
    if [[ ! -f "$config_file" ]]; then
        echo "INFO: configuration file not found at $config_file (this is normal for new installations)"
        return 0
    fi
    
    # Check if configuration is valid JSON (if it's a JSON config)
    if [[ "$config_file" == *.json ]]; then
        if ! jq empty "$config_file" 2>/dev/null; then
            echo "ERROR: configuration file is not valid JSON"
            return 1
        fi
    fi
    
    echo "OK: configuration file is valid"
    return 0
}

# Check dependencies
check_dependencies() {
    local missing_deps=()
    
    # Check for required commands
    local required_commands=("bash" "sudo")
    for cmd in "${required_commands[@]}"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing_deps+=("$cmd")
        fi
    done
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        echo "CRITICAL: Missing required dependencies: ${missing_deps[*]}"
        return 1
    fi
    
    # Check for optional commands
    local optional_commands=("jq" "bc" "tldr")
    for cmd in "${optional_commands[@]}"; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            echo "INFO: Optional dependency not found: $cmd"
        fi
    done
    
    echo "OK: all required dependencies are available"
    return 0
}

# Run health check
run_health_check() {
    print_info "Running please health check..."
    
    local overall_status="healthy"
    local total_checks=0
    local successful_checks=0
    local failed_checks=0
    
    # Check please script
    ((total_checks++))
    if check_please_script; then
        ((successful_checks++))
    else
        ((failed_checks++))
        overall_status="unhealthy"
    fi
    
    # Check install script
    ((total_checks++))
    if check_install_script; then
        ((successful_checks++))
    else
        ((failed_checks++))
        overall_status="unhealthy"
    fi
    
    # Check uninstall script
    ((total_checks++))
    if check_uninstall_script; then
        ((successful_checks++))
    else
        ((failed_checks++))
        overall_status="unhealthy"
    fi
    
    # Check test suite
    ((total_checks++))
    if check_test_suite; then
        ((successful_checks++))
    else
        ((failed_checks++))
        overall_status="unhealthy"
    fi
    
    # Check configuration
    ((total_checks++))
    if check_configuration; then
        ((successful_checks++))
    else
        ((failed_checks++))
        overall_status="unhealthy"
    fi
    
    # Check dependencies
    ((total_checks++))
    if check_dependencies; then
        ((successful_checks++))
    else
        ((failed_checks++))
        overall_status="unhealthy"
    fi
    
    # Update health file
    local current_time
    current_time=$(date -Iseconds)
    
    jq --arg status "$overall_status" \
       --arg last_check "$current_time" \
       --arg total_checks "$total_checks" \
       --arg successful_checks "$successful_checks" \
       --arg failed_checks "$failed_checks" \
       '.status = $status |
        .last_check = $last_check |
        .total_checks = ($total_checks | tonumber) |
        .successful_checks = ($successful_checks | tonumber) |
        .failed_checks = ($failed_checks | tonumber)' \
       "$HEALTH_FILE" > "${HEALTH_FILE}.tmp" && mv "${HEALTH_FILE}.tmp" "$HEALTH_FILE"
    
    # Log the check
    echo "$(date -Iseconds): Health check completed - Status: $overall_status, Checks: $successful_checks/$total_checks" >> "$MONITOR_LOG"
    
    print_success "Health check completed - Status: $overall_status"
    echo "  Successful checks: $successful_checks/$total_checks"
    
    if [[ $failed_checks -gt 0 ]]; then
        print_warning "Failed checks: $failed_checks"
    fi
}

# Show health status
show_health() {
    if [[ ! -f "$HEALTH_FILE" ]]; then
        print_error "Health file not found. Run 'please-monitor init' first."
        exit 1
    fi
    
    print_info "please Health Status"
    echo ""
    
    local status
    status=$(jq -r '.status' "$HEALTH_FILE")
    local last_check
    last_check=$(jq -r '.last_check' "$HEALTH_FILE")
    local total_checks
    total_checks=$(jq '.total_checks' "$HEALTH_FILE")
    local successful_checks
    successful_checks=$(jq '.successful_checks' "$HEALTH_FILE")
    local failed_checks
    failed_checks=$(jq '.failed_checks' "$HEALTH_FILE")
    
    echo "🏥 Overall Status: $status"
    echo "🕒 Last Check: $last_check"
    echo "📊 Checks: $successful_checks/$total_checks successful"
    
    if [[ $failed_checks -gt 0 ]]; then
        echo "❌ Failed: $failed_checks"
    fi
    
    echo ""
    echo "🔍 Detailed Checks:"
    jq -r '.checks | to_entries | .[] | "  \(.key): \(.value.status) - \(.value.message)"' "$HEALTH_FILE"
}

# Show alerts
show_alerts() {
    if [[ ! -f "$ALERT_FILE" ]]; then
        print_error "Alerts file not found. Run 'please-monitor init' first."
        exit 1
    fi
    
    print_info "please Alerts"
    echo ""
    
    local total_alerts
    total_alerts=$(jq '.total_alerts' "$ALERT_FILE")
    local critical_alerts
    critical_alerts=$(jq '.critical_alerts' "$ALERT_FILE")
    local warning_alerts
    warning_alerts=$(jq '.warning_alerts' "$ALERT_FILE")
    local info_alerts
    info_alerts=$(jq '.info_alerts' "$ALERT_FILE")
    
    echo "📢 Total Alerts: $total_alerts"
    echo "🚨 Critical: $critical_alerts"
    echo "⚠️  Warnings: $warning_alerts"
    echo "ℹ️  Info: $info_alerts"
    echo ""
    
    if [[ $total_alerts -gt 0 ]]; then
        echo "Recent Alerts:"
        jq -r '.alerts | .[] | "  [\(.level)] \(.timestamp): \(.message)"' "$ALERT_FILE" | tail -10
    else
        echo "No alerts found."
    fi
}

# Start monitoring daemon
start_monitor() {
    local interval="${1:-300}"  # 5 minutes default
    
    print_info "Starting please monitoring daemon (interval: ${interval}s)..."
    
    # Create daemon script
    cat > "$MONITOR_DIR/daemon.sh" << EOF
#!/bin/bash
# please monitoring daemon

INTERVAL=$interval
HEALTH_FILE="$HEALTH_FILE"
ALERT_FILE="$ALERT_FILE"
MONITOR_LOG="$MONITOR_LOG"

while true; do
    # Run health check
    if ! ./please-monitor.sh check >/dev/null 2>&1; then
        echo "\$(date -Iseconds): Health check failed" >> "\$MONITOR_LOG"
    fi
    
    sleep "\$INTERVAL"
done
EOF
    
    chmod +x "$MONITOR_DIR/daemon.sh"
    
    # Start daemon in background
    nohup "$MONITOR_DIR/daemon.sh" > "$MONITOR_DIR/daemon.log" 2>&1 &
    echo $! > "$MONITOR_DIR/daemon.pid"
    
    print_success "Monitoring daemon started (PID: $(cat "$MONITOR_DIR/daemon.pid"))"
}

# Stop monitoring daemon
stop_monitor() {
    if [[ -f "$MONITOR_DIR/daemon.pid" ]]; then
        local pid
        pid=$(cat "$MONITOR_DIR/daemon.pid")
        
        if kill "$pid" 2>/dev/null; then
            print_success "Monitoring daemon stopped (PID: $pid)"
        else
            print_warning "Could not stop monitoring daemon (PID: $pid)"
        fi
        
        rm -f "$MONITOR_DIR/daemon.pid"
    else
        print_warning "No monitoring daemon found"
    fi
}

# Show help
show_help() {
    cat << 'EOF'
please-monitor — Monitoring and Health Check Tool

USAGE:
    please-monitor [COMMAND] [OPTIONS]

COMMANDS:
    init                    Initialize monitoring
    check                   Run health check
    status                  Show health status
    alerts                  Show alerts
    start [INTERVAL]        Start monitoring daemon
    stop                    Stop monitoring daemon
    logs                    Show monitoring logs
    help                    Show this help

OPTIONS:
    -h, --help             Show this help message
    -v, --verbose           Verbose output

EXAMPLES:
    please-monitor init
    please-monitor check
    please-monitor status
    please-monitor start 300

For more information, see: https://github.com/makalin/please
EOF
}

# Main function
main() {
    local command="${1:-help}"
    shift || true
    
    case "$command" in
        init)
            init_monitor
            ;;
        check)
            run_health_check
            ;;
        status)
            show_health
            ;;
        alerts)
            show_alerts
            ;;
        start)
            start_monitor "$@"
            ;;
        stop)
            stop_monitor
            ;;
        logs)
            if [[ -f "$MONITOR_LOG" ]]; then
                tail -20 "$MONITOR_LOG"
            else
                print_warning "No monitoring logs found"
            fi
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -v|--verbose)
            VERBOSE=1
            shift
            ;;
        *)
            break
            ;;
    esac
done

# Run main function
main "$@"
