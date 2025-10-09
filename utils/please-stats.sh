#!/bin/bash
# please-stats — Statistics and Analytics Tool
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Configuration
STATS_DIR="${PLEASE_STATS_DIR:-$HOME/.config/please/stats}"
STATS_FILE="$STATS_DIR/please_stats.json"
LOG_FILE="${PLEASE_LOG:-$HOME/.please.log}"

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

# Initialize statistics
init_stats() {
    print_info "Initializing please statistics..."
    
    # Create stats directory
    mkdir -p "$STATS_DIR"
    
    # Create initial stats file if it doesn't exist
    if [[ ! -f "$STATS_FILE" ]]; then
        cat > "$STATS_FILE" << 'EOF'
{
  "version": "1.0.0",
  "created": "$(date -Iseconds)",
  "total_retries": 0,
  "successful_retries": 0,
  "failed_retries": 0,
  "commands": {},
  "daily_stats": {},
  "hourly_stats": {},
  "most_common_commands": [],
  "average_cooldown": 0,
  "total_cooldown_time": 0,
  "teach_mode_usage": 0,
  "log_file_usage": 0,
  "last_updated": "$(date -Iseconds)"
}
EOF
        print_success "Statistics file created: $STATS_FILE"
    else
        print_warning "Statistics file already exists: $STATS_FILE"
    fi
    
    print_success "Statistics initialized successfully"
}

# Record a retry attempt
record_retry() {
    local command="$1"
    local success="${2:-true}"
    local cooldown="${3:-1}"
    
    # Ensure stats file exists
    if [[ ! -f "$STATS_FILE" ]]; then
        init_stats
    fi
    
    # Update statistics
    local current_date
    current_date=$(date +%Y-%m-%d)
    local current_hour
    current_hour=$(date +%H)
    
    # Increment counters
    local total_retries
    total_retries=$(jq '.total_retries + 1' "$STATS_FILE")
    
    local successful_retries
    if [[ "$success" == "true" ]]; then
        successful_retries=$(jq '.successful_retries + 1' "$STATS_FILE")
    else
        successful_retries=$(jq '.successful_retries' "$STATS_FILE")
    fi
    
    local failed_retries
    if [[ "$success" == "false" ]]; then
        failed_retries=$(jq '.failed_retries + 1' "$STATS_FILE")
    else
        failed_retries=$(jq '.failed_retries' "$STATS_FILE")
    fi
    
    # Update command statistics
    local command_count
    command_count=$(jq --arg cmd "$command" '.commands[$cmd] // 0' "$STATS_FILE")
    command_count=$((command_count + 1))
    
    # Update daily statistics
    local daily_count
    daily_count=$(jq --arg date "$current_date" '.daily_stats[$date] // 0' "$STATS_FILE")
    daily_count=$((daily_count + 1))
    
    # Update hourly statistics
    local hourly_count
    hourly_count=$(jq --arg hour "$current_hour" '.hourly_stats[$hour] // 0' "$STATS_FILE")
    hourly_count=$((hourly_count + 1))
    
    # Update average cooldown
    local total_cooldown
    total_cooldown=$(jq '.total_cooldown_time' "$STATS_FILE")
    total_cooldown=$((total_cooldown + cooldown))
    
    local average_cooldown
    average_cooldown=$(echo "scale=2; $total_cooldown / $total_retries" | bc -l)
    
    # Update JSON file
    jq --arg total "$total_retries" \
       --arg successful "$successful_retries" \
       --arg failed "$failed_retries" \
       --arg cmd "$command" \
       --arg count "$command_count" \
       --arg date "$current_date" \
       --arg daily_count "$daily_count" \
       --arg hour "$current_hour" \
       --arg hourly_count "$hourly_count" \
       --arg cooldown "$cooldown" \
       --arg total_cooldown "$total_cooldown" \
       --arg average_cooldown "$average_cooldown" \
       --arg last_updated "$(date -Iseconds)" \
       '.total_retries = ($total | tonumber) |
        .successful_retries = ($successful | tonumber) |
        .failed_retries = ($failed | tonumber) |
        .commands[$cmd] = ($count | tonumber) |
        .daily_stats[$date] = ($daily_count | tonumber) |
        .hourly_stats[$hour] = ($hourly_count | tonumber) |
        .total_cooldown_time = ($total_cooldown | tonumber) |
        .average_cooldown = ($average_cooldown | tonumber) |
        .last_updated = $last_updated' \
       "$STATS_FILE" > "${STATS_FILE}.tmp" && mv "${STATS_FILE}.tmp" "$STATS_FILE"
}

# Show statistics
show_stats() {
    if [[ ! -f "$STATS_FILE" ]]; then
        print_error "Statistics file not found. Run 'please-stats init' first."
        exit 1
    fi
    
    print_info "please Statistics"
    echo ""
    
    # Basic statistics
    local total_retries
    total_retries=$(jq '.total_retries' "$STATS_FILE")
    local successful_retries
    successful_retries=$(jq '.successful_retries' "$STATS_FILE")
    local failed_retries
    failed_retries=$(jq '.failed_retries' "$STATS_FILE")
    local success_rate
    success_rate=$(echo "scale=2; $successful_retries * 100 / $total_retries" | bc -l 2>/dev/null || echo "0")
    
    echo "📊 Basic Statistics:"
    echo "  Total retries: $total_retries"
    echo "  Successful: $successful_retries"
    echo "  Failed: $failed_retries"
    echo "  Success rate: ${success_rate}%"
    echo ""
    
    # Cooldown statistics
    local average_cooldown
    average_cooldown=$(jq '.average_cooldown' "$STATS_FILE")
    local total_cooldown
    total_cooldown=$(jq '.total_cooldown_time' "$STATS_FILE")
    
    echo "⏱️  Cooldown Statistics:"
    echo "  Average cooldown: ${average_cooldown}s"
    echo "  Total cooldown time: ${total_cooldown}s"
    echo ""
    
    # Most common commands
    echo "🔥 Most Common Commands:"
    jq -r '.commands | to_entries | sort_by(.value) | reverse | .[0:5] | .[] | "  \(.key): \(.value) times"' "$STATS_FILE"
    echo ""
    
    # Daily statistics
    echo "📅 Daily Statistics (Last 7 days):"
    jq -r '.daily_stats | to_entries | sort_by(.key) | reverse | .[0:7] | .[] | "  \(.key): \(.value) retries"' "$STATS_FILE"
    echo ""
    
    # Hourly statistics
    echo "🕐 Hourly Statistics:"
    jq -r '.hourly_stats | to_entries | sort_by(.key) | .[] | "  \(.key):00 - \(.value) retries"' "$STATS_FILE"
    echo ""
    
    # Last updated
    local last_updated
    last_updated=$(jq -r '.last_updated' "$STATS_FILE")
    echo "🕒 Last updated: $last_updated"
}

# Show detailed statistics
show_detailed_stats() {
    if [[ ! -f "$STATS_FILE" ]]; then
        print_error "Statistics file not found. Run 'please-stats init' first."
        exit 1
    fi
    
    print_info "Detailed please Statistics"
    echo ""
    
    # Show full JSON
    jq '.' "$STATS_FILE"
}

# Export statistics
export_stats() {
    local format="${1:-json}"
    local output_file="${2:-please-stats-$(date +%Y%m%d-%H%M%S).$format}"
    
    if [[ ! -f "$STATS_FILE" ]]; then
        print_error "Statistics file not found"
        exit 1
    fi
    
    print_info "Exporting statistics to $output_file"
    
    case "$format" in
        json)
            cp "$STATS_FILE" "$output_file"
            ;;
        csv)
            # Convert to CSV format
            echo "date,retries" > "$output_file"
            jq -r '.daily_stats | to_entries | .[] | "\(.key),\(.value)"' "$STATS_FILE" >> "$output_file"
            ;;
        txt)
            show_stats > "$output_file"
            ;;
        *)
            print_error "Unsupported format: $format"
            exit 1
            ;;
    esac
    
    print_success "Statistics exported to $output_file"
}

# Reset statistics
reset_stats() {
    if [[ "${FORCE:-0}" != "1" ]]; then
        print_warning "This will reset all statistics."
        read -p "Are you sure? [y/N]: " -r
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Reset cancelled"
            exit 0
        fi
    fi
    
    print_info "Resetting statistics..."
    
    # Backup current stats
    if [[ -f "$STATS_FILE" ]]; then
        cp "$STATS_FILE" "${STATS_FILE}.backup.$(date +%Y%m%d-%H%M%S)"
    fi
    
    # Remove current stats
    rm -f "$STATS_FILE"
    
    # Reinitialize
    init_stats
    
    print_success "Statistics reset successfully"
}

# Show help
show_help() {
    cat << 'EOF'
please-stats — Statistics and Analytics Tool

USAGE:
    please-stats [COMMAND] [OPTIONS]

COMMANDS:
    init                    Initialize statistics
    record COMMAND SUCCESS  Record a retry attempt
    show                    Show basic statistics
    detailed                Show detailed statistics
    export [FORMAT] [FILE]  Export statistics
    reset                   Reset all statistics
    help                    Show this help

OPTIONS:
    -h, --help             Show this help message
    -v, --verbose           Verbose output
    -f, --force             Force operation

FORMATS:
    json                    JSON format (default)
    csv                     CSV format
    txt                     Text format

EXAMPLES:
    please-stats init
    please-stats show
    please-stats export csv stats.csv
    please-stats reset

For more information, see: https://github.com/makalin/please
EOF
}

# Main function
main() {
    local command="${1:-help}"
    shift || true
    
    case "$command" in
        init)
            init_stats
            ;;
        record)
            if [[ $# -lt 2 ]]; then
                print_error "Usage: please-stats record COMMAND SUCCESS [COOLDOWN]"
                exit 1
            fi
            record_retry "$1" "$2" "${3:-1}"
            ;;
        show)
            show_stats
            ;;
        detailed)
            show_detailed_stats
            ;;
        export)
            export_stats "$@"
            ;;
        reset)
            reset_stats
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
        -f|--force)
            FORCE=1
            shift
            ;;
        *)
            break
            ;;
    esac
done

# Run main function
main "$@"
