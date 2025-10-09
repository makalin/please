#!/bin/bash
# please-manager — Central Management Tool
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Configuration
MANAGER_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$MANAGER_DIR")"
UTILS_DIR="$MANAGER_DIR"
PLUGINS_DIR="$PROJECT_DIR/plugins"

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
please-manager — Central Management Tool

USAGE:
    please-manager [COMMAND] [OPTIONS]

COMMANDS:
    install                    Install please and all tools
    uninstall                  Uninstall please and all tools
    update                     Update please and all tools
    status                     Show status of all components
    config                     Manage configuration
    stats                      Show statistics
    monitor                    Run monitoring
    benchmark                  Run benchmarks
    helper                     Run helper tools
    plugins                    Manage plugins
    test                       Run all tests
    clean                      Clean up files
    backup                     Backup everything
    restore                    Restore from backup
    doctor                     Run system diagnostics
    info                       Show system information
    help                       Show this help

OPTIONS:
    -h, --help                Show this help message
    -v, --verbose             Verbose output
    -f, --force               Force operation
    -y, --yes                 Skip confirmation prompts

EXAMPLES:
    please-manager install
    please-manager status
    please-manager config set cooldown 2
    please-manager plugins list
    please-manager test

For more information, see: https://github.com/makalin/please
EOF
}

# Install everything
install_all() {
    print_info "Installing please and all tools..."
    
    # Install main please
    if [[ -f "$PROJECT_DIR/install.sh" ]]; then
        "$PROJECT_DIR/install.sh" --yes
    else
        print_error "Install script not found"
        exit 1
    fi
    
    # Install utilities
    for util in "$UTILS_DIR"/*.sh; do
        if [[ -f "$util" && "$(basename "$util")" != "please-manager.sh" ]]; then
            local util_name
            util_name=$(basename "$util" .sh)
            print_info "Installing $util_name..."
            # Copy to local bin
            cp "$util" "$HOME/.local/bin/$util_name"
            chmod +x "$HOME/.local/bin/$util_name"
        fi
    done
    
    # Install plugins
    if [[ -d "$PLUGINS_DIR" ]]; then
        mkdir -p "$HOME/.config/please/plugins"
        for plugin in "$PLUGINS_DIR"/*.sh; do
            if [[ -f "$plugin" ]]; then
                local plugin_name
                plugin_name=$(basename "$plugin")
                print_info "Installing plugin $plugin_name..."
                cp "$plugin" "$HOME/.config/please/plugins/$plugin_name"
                chmod +x "$HOME/.config/please/plugins/$plugin_name"
            fi
        done
    fi
    
    print_success "Installation completed"
}

# Uninstall everything
uninstall_all() {
    print_info "Uninstalling please and all tools..."
    
    # Uninstall main please
    if [[ -f "$PROJECT_DIR/uninstall.sh" ]]; then
        "$PROJECT_DIR/uninstall.sh" --yes
    fi
    
    # Remove utilities
    for util in "$UTILS_DIR"/*.sh; do
        if [[ -f "$util" && "$(basename "$util")" != "please-manager.sh" ]]; then
            local util_name
            util_name=$(basename "$util" .sh)
            if [[ -f "$HOME/.local/bin/$util_name" ]]; then
                print_info "Removing $util_name..."
                rm -f "$HOME/.local/bin/$util_name"
            fi
        fi
    done
    
    # Remove plugins
    if [[ -d "$HOME/.config/please/plugins" ]]; then
        print_info "Removing plugins..."
        rm -rf "$HOME/.config/please/plugins"
    fi
    
    print_success "Uninstallation completed"
}

# Update everything
update_all() {
    print_info "Updating please and all tools..."
    
    # Update main please
    if [[ -d "$PROJECT_DIR/.git" ]]; then
        cd "$PROJECT_DIR"
        git pull origin main
    else
        print_warning "Not a git repository, cannot update"
    fi
    
    # Reinstall utilities
    for util in "$UTILS_DIR"/*.sh; do
        if [[ -f "$util" && "$(basename "$util")" != "please-manager.sh" ]]; then
            local util_name
            util_name=$(basename "$util" .sh)
            print_info "Updating $util_name..."
            cp "$util" "$HOME/.local/bin/$util_name"
            chmod +x "$HOME/.local/bin/$util_name"
        fi
    done
    
    print_success "Update completed"
}

# Show status
show_status() {
    print_info "please System Status"
    echo ""
    
    # Check main please
    if command -v please >/dev/null 2>&1; then
        print_success "please: $(please --version 2>/dev/null || echo "Installed")"
    else
        print_error "please: Not installed"
    fi
    
    # Check utilities
    echo ""
    echo "Utilities:"
    for util in "$UTILS_DIR"/*.sh; do
        if [[ -f "$util" && "$(basename "$util")" != "please-manager.sh" ]]; then
            local util_name
            util_name=$(basename "$util" .sh)
            if command -v "$util_name" >/dev/null 2>&1; then
                print_success "$util_name: Installed"
            else
                print_error "$util_name: Not installed"
            fi
        fi
    done
    
    # Check plugins
    echo ""
    echo "Plugins:"
    if [[ -d "$HOME/.config/please/plugins" ]]; then
        for plugin in "$HOME/.config/please/plugins"/*.sh; do
            if [[ -f "$plugin" ]]; then
                local plugin_name
                plugin_name=$(basename "$plugin")
                print_success "$plugin_name: Installed"
            fi
        done
    else
        print_warning "No plugins directory found"
    fi
    
    # Check configuration
    echo ""
    echo "Configuration:"
    if [[ -f "$HOME/.config/please/config" ]]; then
        print_success "Config file: Found"
    else
        print_warning "Config file: Not found"
    fi
}

# Manage configuration
manage_config() {
    local command="${1:-help}"
    shift || true
    
    case "$command" in
        set)
            if [[ $# -lt 2 ]]; then
                print_error "Usage: please-manager config set KEY VALUE"
                exit 1
            fi
            if command -v please-config >/dev/null 2>&1; then
                please-config set "$1" "$2"
            else
                print_error "please-config not found"
                exit 1
            fi
            ;;
        get)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-manager config get KEY"
                exit 1
            fi
            if command -v please-config >/dev/null 2>&1; then
                please-config get "$1"
            else
                print_error "please-config not found"
                exit 1
            fi
            ;;
        list)
            if command -v please-config >/dev/null 2>&1; then
                please-config list
            else
                print_error "please-config not found"
                exit 1
            fi
            ;;
        *)
            print_error "Unknown config command: $command"
            exit 1
            ;;
    esac
}

# Show statistics
show_stats() {
    if command -v please-stats >/dev/null 2>&1; then
        please-stats show
    else
        print_error "please-stats not found"
        exit 1
    fi
}

# Run monitoring
run_monitor() {
    if command -v please-monitor >/dev/null 2>&1; then
        please-monitor "$@"
    else
        print_error "please-monitor not found"
        exit 1
    fi
}

# Run benchmarks
run_benchmark() {
    if command -v please-benchmark >/dev/null 2>&1; then
        please-benchmark "$@"
    else
        print_error "please-benchmark not found"
        exit 1
    fi
}

# Run helper tools
run_helper() {
    if command -v please-helper >/dev/null 2>&1; then
        please-helper "$@"
    else
        print_error "please-helper not found"
        exit 1
    fi
}

# Manage plugins
manage_plugins() {
    local command="${1:-list}"
    shift || true
    
    case "$command" in
        list)
            print_info "Available plugins:"
            if [[ -d "$HOME/.config/please/plugins" ]]; then
                for plugin in "$HOME/.config/please/plugins"/*.sh; do
                    if [[ -f "$plugin" ]]; then
                        echo "  $(basename "$plugin")"
                    fi
                done
            else
                print_warning "No plugins directory found"
            fi
            ;;
        install)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-manager plugins install PLUGIN_NAME"
                exit 1
            fi
            local plugin_name="$1"
            if [[ -f "$PLUGINS_DIR/$plugin_name.sh" ]]; then
                mkdir -p "$HOME/.config/please/plugins"
                cp "$PLUGINS_DIR/$plugin_name.sh" "$HOME/.config/please/plugins/$plugin_name.sh"
                chmod +x "$HOME/.config/please/plugins/$plugin_name.sh"
                print_success "Plugin $plugin_name installed"
            else
                print_error "Plugin $plugin_name not found"
                exit 1
            fi
            ;;
        uninstall)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-manager plugins uninstall PLUGIN_NAME"
                exit 1
            fi
            local plugin_name="$1"
            if [[ -f "$HOME/.config/please/plugins/$plugin_name.sh" ]]; then
                rm -f "$HOME/.config/please/plugins/$plugin_name.sh"
                print_success "Plugin $plugin_name uninstalled"
            else
                print_error "Plugin $plugin_name not found"
                exit 1
            fi
            ;;
        *)
            print_error "Unknown plugin command: $command"
            exit 1
            ;;
    esac
}

# Run all tests
run_tests() {
    print_info "Running all tests..."
    
    # Run main tests
    if [[ -f "$PROJECT_DIR/tests/run_tests.sh" ]]; then
        "$PROJECT_DIR/tests/run_tests.sh"
    else
        print_warning "Test runner not found"
    fi
}

# Clean up files
clean_files() {
    print_info "Cleaning up files..."
    
    # Run helper clean
    if command -v please-helper >/dev/null 2>&1; then
        please-helper clean
    fi
    
    # Clean temporary files
    find /tmp -name "please*" -type f -delete 2>/dev/null || true
    
    print_success "Cleanup completed"
}

# Backup everything
backup_all() {
    local backup_file="${1:-please-backup-$(date +%Y%m%d-%H%M%S).tar.gz}"
    
    print_info "Creating backup: $backup_file"
    
    # Create backup
    tar -czf "$backup_file" \
        -C "$HOME" \
        .config/please \
        .local/bin/please* \
        .bashrc .zshrc .config/fish/config.fish 2>/dev/null || true
    
    print_success "Backup created: $backup_file"
}

# Restore from backup
restore_all() {
    local backup_file="$1"
    
    if [[ ! -f "$backup_file" ]]; then
        print_error "Backup file not found: $backup_file"
        exit 1
    fi
    
    print_info "Restoring from backup: $backup_file"
    
    # Extract backup
    tar -xzf "$backup_file" -C "$HOME"
    
    print_success "Restore completed"
}

# Run system diagnostics
run_doctor() {
    if command -v please-helper >/dev/null 2>&1; then
        please-helper doctor
    else
        print_error "please-helper not found"
        exit 1
    fi
}

# Show system information
show_info() {
    if command -v please-helper >/dev/null 2>&1; then
        please-helper info
    else
        print_error "please-helper not found"
        exit 1
    fi
}

# Main function
main() {
    local command="${1:-help}"
    shift || true
    
    case "$command" in
        install)
            install_all
            ;;
        uninstall)
            uninstall_all
            ;;
        update)
            update_all
            ;;
        status)
            show_status
            ;;
        config)
            manage_config "$@"
            ;;
        stats)
            show_stats
            ;;
        monitor)
            run_monitor "$@"
            ;;
        benchmark)
            run_benchmark "$@"
            ;;
        helper)
            run_helper "$@"
            ;;
        plugins)
            manage_plugins "$@"
            ;;
        test)
            run_tests
            ;;
        clean)
            clean_files
            ;;
        backup)
            backup_all "$@"
            ;;
        restore)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-manager restore BACKUP_FILE"
                exit 1
            fi
            restore_all "$1"
            ;;
        doctor)
            run_doctor
            ;;
        info)
            show_info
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
        -y|--yes)
            YES=1
            shift
            ;;
        *)
            break
            ;;
    esac
done

# Run main function
main "$@"
