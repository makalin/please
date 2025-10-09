#!/bin/bash
# please-config — Configuration Management Tool
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Configuration
CONFIG_DIR="${PLEASE_CONFIG_DIR:-$HOME/.config/please}"
CONFIG_FILE="$CONFIG_DIR/config"
DEFAULT_CONFIG_FILE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/config/default.conf"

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

# Show help
show_help() {
    cat << 'EOF'
please-config — Configuration Management Tool

USAGE:
    please-config [COMMAND] [OPTIONS]

COMMANDS:
    init                    Initialize configuration
    set KEY VALUE          Set configuration value
    get KEY                Get configuration value
    list                   List all configuration
    reset                  Reset to defaults
    validate               Validate configuration
    export                 Export configuration
    import FILE            Import configuration
    backup                 Backup current configuration
    restore FILE           Restore from backup

OPTIONS:
    -h, --help             Show this help message
    -v, --verbose           Verbose output
    -f, --force             Force operation

EXAMPLES:
    please-config init
    please-config set cooldown 2
    please-config get cooldown
    please-config list
    please-config backup

For more information, see: https://github.com/makalin/please
EOF
}

# Initialize configuration
init_config() {
    print_info "Initializing please configuration..."
    
    # Create config directory
    mkdir -p "$CONFIG_DIR"
    
    # Create default config if it doesn't exist
    if [[ ! -f "$CONFIG_FILE" ]]; then
        cat > "$CONFIG_FILE" << 'EOF'
# please Configuration File
# Generated on $(date)

# Cooldown time in seconds (default: 1)
cooldown=1

# Enable teach mode (0 or 1, default: 0)
teach=0

# Log file path (empty to disable, default: empty)
log_file=

# Enable verbose output (0 or 1, default: 0)
verbose=0

# Enable debug mode (0 or 1, default: 0)
debug=0

# Custom retry message (empty for default)
retry_message=

# Enable sound notifications (0 or 1, default: 0)
sound=0

# Maximum retry attempts (0 for unlimited, default: 0)
max_retries=0

# Enable analytics (0 or 1, default: 0)
analytics=0

# Custom sudo command (empty for default)
sudo_cmd=

# Enable confirmation prompt (0 or 1, default: 0)
confirm=0

# Custom confirmation message
confirm_message="Retry with sudo? [y/N]: "

# Enable history logging (0 or 1, default: 0)
history=0

# History file path
history_file="$HOME/.please_history"

# Enable statistics (0 or 1, default: 0)
statistics=0

# Statistics file path
statistics_file="$HOME/.please_stats"

# Enable auto-update (0 or 1, default: 0)
auto_update=0

# Update check interval in days (default: 7)
update_interval=7

# Enable plugin system (0 or 1, default: 0)
plugins=0

# Plugin directory
plugin_dir="$HOME/.config/please/plugins"

# Enable custom themes (0 or 1, default: 0)
themes=0

# Theme name (default: default)
theme=default

# Theme directory
theme_dir="$HOME/.config/please/themes"
EOF
        print_success "Configuration file created: $CONFIG_FILE"
    else
        print_warning "Configuration file already exists: $CONFIG_FILE"
    fi
    
    # Set permissions
    chmod 600 "$CONFIG_FILE"
    
    print_success "Configuration initialized successfully"
}

# Set configuration value
set_config() {
    local key="$1"
    local value="$2"
    
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_error "Configuration file not found. Run 'please-config init' first."
        exit 1
    fi
    
    print_info "Setting $key = $value"
    
    # Update or add the key-value pair
    if grep -q "^$key=" "$CONFIG_FILE"; then
        sed -i.bak "s/^$key=.*/$key=$value/" "$CONFIG_FILE"
    else
        echo "$key=$value" >> "$CONFIG_FILE"
    fi
    
    print_success "Configuration updated"
}

# Get configuration value
get_config() {
    local key="$1"
    
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_error "Configuration file not found. Run 'please-config init' first."
        exit 1
    fi
    
    local value
    value=$(grep "^$key=" "$CONFIG_FILE" 2>/dev/null | cut -d'=' -f2- || echo "")
    
    if [[ -n "$value" ]]; then
        echo "$value"
    else
        print_error "Configuration key '$key' not found"
        exit 1
    fi
}

# List all configuration
list_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_error "Configuration file not found. Run 'please-config init' first."
        exit 1
    fi
    
    print_info "Current configuration:"
    echo ""
    
    # Show configuration in a nice format
    while IFS='=' read -r key value; do
        if [[ -n "$key" && ! "$key" =~ ^# ]]; then
            printf "  %-20s = %s\n" "$key" "$value"
        fi
    done < "$CONFIG_FILE"
}

# Reset configuration to defaults
reset_config() {
    if [[ "${FORCE:-0}" != "1" ]]; then
        print_warning "This will reset all configuration to defaults."
        read -p "Are you sure? [y/N]: " -r
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Reset cancelled"
            exit 0
        fi
    fi
    
    print_info "Resetting configuration to defaults..."
    
    # Backup current config
    if [[ -f "$CONFIG_FILE" ]]; then
        cp "$CONFIG_FILE" "${CONFIG_FILE}.backup.$(date +%Y%m%d-%H%M%S)"
    fi
    
    # Remove current config
    rm -f "$CONFIG_FILE"
    
    # Reinitialize
    init_config
    
    print_success "Configuration reset to defaults"
}

# Validate configuration
validate_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_error "Configuration file not found"
        exit 1
    fi
    
    print_info "Validating configuration..."
    
    local errors=0
    
    # Check required keys
    local required_keys=("cooldown" "teach" "verbose" "debug")
    for key in "${required_keys[@]}"; do
        if ! grep -q "^$key=" "$CONFIG_FILE"; then
            print_error "Missing required key: $key"
            ((errors++))
        fi
    done
    
    # Validate cooldown
    local cooldown
    cooldown=$(get_config "cooldown" 2>/dev/null || echo "")
    if [[ -n "$cooldown" ]]; then
        if ! [[ "$cooldown" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
            print_error "Invalid cooldown value: $cooldown (must be a number)"
            ((errors++))
        fi
    fi
    
    # Validate boolean values
    local boolean_keys=("teach" "verbose" "debug" "sound" "analytics" "confirm" "history" "statistics" "auto_update" "plugins" "themes")
    for key in "${boolean_keys[@]}"; do
        local value
        value=$(get_config "$key" 2>/dev/null || echo "")
        if [[ -n "$value" && "$value" != "0" && "$value" != "1" ]]; then
            print_error "Invalid $key value: $value (must be 0 or 1)"
            ((errors++))
        fi
    done
    
    if [[ $errors -eq 0 ]]; then
        print_success "Configuration is valid"
    else
        print_error "Configuration has $errors error(s)"
        exit 1
    fi
}

# Export configuration
export_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_error "Configuration file not found"
        exit 1
    fi
    
    local output_file="${1:-please-config-$(date +%Y%m%d-%H%M%S).conf}"
    
    print_info "Exporting configuration to $output_file"
    
    cp "$CONFIG_FILE" "$output_file"
    
    print_success "Configuration exported to $output_file"
}

# Import configuration
import_config() {
    local input_file="$1"
    
    if [[ ! -f "$input_file" ]]; then
        print_error "Import file not found: $input_file"
        exit 1
    fi
    
    print_info "Importing configuration from $input_file"
    
    # Backup current config
    if [[ -f "$CONFIG_FILE" ]]; then
        cp "$CONFIG_FILE" "${CONFIG_FILE}.backup.$(date +%Y%m%d-%H%M%S)"
    fi
    
    # Import new config
    cp "$input_file" "$CONFIG_FILE"
    
    # Validate imported config
    validate_config
    
    print_success "Configuration imported successfully"
}

# Backup configuration
backup_config() {
    local backup_file="$CONFIG_DIR/backup-$(date +%Y%m%d-%H%M%S).conf"
    
    if [[ ! -f "$CONFIG_FILE" ]]; then
        print_error "Configuration file not found"
        exit 1
    fi
    
    print_info "Creating backup: $backup_file"
    
    cp "$CONFIG_FILE" "$backup_file"
    
    print_success "Backup created: $backup_file"
}

# Restore from backup
restore_config() {
    local backup_file="$1"
    
    if [[ ! -f "$backup_file" ]]; then
        print_error "Backup file not found: $backup_file"
        exit 1
    fi
    
    print_info "Restoring from backup: $backup_file"
    
    # Backup current config
    if [[ -f "$CONFIG_FILE" ]]; then
        cp "$CONFIG_FILE" "${CONFIG_FILE}.backup.$(date +%Y%m%d-%H%M%S)"
    fi
    
    # Restore from backup
    cp "$backup_file" "$CONFIG_FILE"
    
    # Validate restored config
    validate_config
    
    print_success "Configuration restored successfully"
}

# Apply configuration to environment
apply_config() {
    if [[ ! -f "$CONFIG_FILE" ]]; then
        return 0
    fi
    
    # Source the configuration
    source "$CONFIG_FILE"
    
    # Apply to environment
    export PLEASE_COOLDOWN="${cooldown:-1}"
    export PLEASE_TEACH="${teach:-0}"
    export PLEASE_LOG="${log_file:-}"
    export PLEASE_VERBOSE="${verbose:-0}"
    export PLEASE_DEBUG="${debug:-0}"
    export PLEASE_SOUND="${sound:-0}"
    export PLEASE_MAX_RETRIES="${max_retries:-0}"
    export PLEASE_ANALYTICS="${analytics:-0}"
    export PLEASE_SUDO_CMD="${sudo_cmd:-}"
    export PLEASE_CONFIRM="${confirm:-0}"
    export PLEASE_HISTORY="${history:-0}"
    export PLEASE_STATISTICS="${statistics:-0}"
    export PLEASE_AUTO_UPDATE="${auto_update:-0}"
    export PLEASE_PLUGINS="${plugins:-0}"
    export PLEASE_THEMES="${themes:-0}"
}

# Main function
main() {
    local command="${1:-help}"
    shift || true
    
    case "$command" in
        init)
            init_config
            ;;
        set)
            if [[ $# -lt 2 ]]; then
                print_error "Usage: please-config set KEY VALUE"
                exit 1
            fi
            set_config "$1" "$2"
            ;;
        get)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-config get KEY"
                exit 1
            fi
            get_config "$1"
            ;;
        list)
            list_config
            ;;
        reset)
            reset_config
            ;;
        validate)
            validate_config
            ;;
        export)
            export_config "$@"
            ;;
        import)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-config import FILE"
                exit 1
            fi
            import_config "$1"
            ;;
        backup)
            backup_config
            ;;
        restore)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-config restore FILE"
                exit 1
            fi
            restore_config "$1"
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
