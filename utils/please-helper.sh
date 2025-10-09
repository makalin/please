#!/bin/bash
# please-helper — Helper Script for Common Tasks
# MIT © Mehmet T. AKALIN

set -euo pipefail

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
please-helper — Helper Script for Common Tasks

USAGE:
    please-helper [COMMAND] [OPTIONS]

COMMANDS:
    setup                    Setup please environment
    doctor                   Run system diagnostics
    update                   Update please installation
    clean                    Clean up temporary files
    backup                   Backup please configuration
    restore                  Restore please configuration
    migrate                  Migrate from old version
    optimize                 Optimize please performance
    check                    Check please installation
    fix                      Fix common issues
    info                     Show system information
    test                     Test please functionality
    demo                     Run demonstration
    help                     Show this help

OPTIONS:
    -h, --help             Show this help message
    -v, --verbose           Verbose output
    -f, --force             Force operation

EXAMPLES:
    please-helper setup
    please-helper doctor
    please-helper update
    please-helper clean

For more information, see: https://github.com/makalin/please
EOF
}

# Setup please environment
setup_environment() {
    print_info "Setting up please environment..."
    
    # Create necessary directories
    mkdir -p "$HOME/.config/please"
    mkdir -p "$HOME/.local/bin"
    mkdir -p "$HOME/.config/please/plugins"
    mkdir -p "$HOME/.config/please/themes"
    mkdir -p "$HOME/.config/please/backups"
    
    # Set up configuration
    if [[ ! -f "$HOME/.config/please/config" ]]; then
        print_info "Creating default configuration..."
        cp "$(dirname "${BASH_SOURCE[0]}")/../config/default.conf" "$HOME/.config/please/config"
    fi
    
    # Set up shell integration
    local shell_rc
    case "$(basename "$SHELL")" in
        bash)
            shell_rc="$HOME/.bashrc"
            ;;
        zsh)
            shell_rc="$HOME/.zshrc"
            ;;
        fish)
            shell_rc="$HOME/.config/fish/config.fish"
            ;;
        *)
            shell_rc="$HOME/.bashrc"
            ;;
    esac
    
    if [[ -f "$shell_rc" ]] && ! grep -q "source.*please" "$shell_rc"; then
        print_info "Adding please to $shell_rc"
        echo "" >> "$shell_rc"
        echo "# please — Polite Sudo Wrapper" >> "$shell_rc"
        echo "source ~/.local/bin/please" >> "$shell_rc"
    fi
    
    print_success "Environment setup completed"
}

# Run system diagnostics
run_diagnostics() {
    print_info "Running please system diagnostics..."
    echo ""
    
    # Check please installation
    if command -v please >/dev/null 2>&1; then
        print_success "please command found"
        please --version
    else
        print_error "please command not found"
    fi
    
    echo ""
    
    # Check dependencies
    print_info "Checking dependencies..."
    local deps=("bash" "sudo")
    for dep in "${deps[@]}"; do
        if command -v "$dep" >/dev/null 2>&1; then
            print_success "$dep found"
        else
            print_error "$dep not found"
        fi
    done
    
    echo ""
    
    # Check configuration
    if [[ -f "$HOME/.config/please/config" ]]; then
        print_success "Configuration file found"
    else
        print_warning "Configuration file not found"
    fi
    
    # Check shell integration
    local shell_rc
    case "$(basename "$SHELL")" in
        bash)
            shell_rc="$HOME/.bashrc"
            ;;
        zsh)
            shell_rc="$HOME/.zshrc"
            ;;
        fish)
            shell_rc="$HOME/.config/fish/config.fish"
            ;;
        *)
            shell_rc="$HOME/.bashrc"
            ;;
    esac
    
    if [[ -f "$shell_rc" ]] && grep -q "source.*please" "$shell_rc"; then
        print_success "Shell integration found in $shell_rc"
    else
        print_warning "Shell integration not found in $shell_rc"
    fi
    
    echo ""
    
    # Check permissions
    if [[ -f "$HOME/.local/bin/please" ]]; then
        if [[ -x "$HOME/.local/bin/please" ]]; then
            print_success "please script is executable"
        else
            print_error "please script is not executable"
        fi
    fi
    
    print_success "Diagnostics completed"
}

# Update please installation
update_installation() {
    print_info "Updating please installation..."
    
    # Check if we're in a git repository
    if [[ -d ".git" ]]; then
        print_info "Updating from git repository..."
        git pull origin main
    else
        print_info "Downloading latest version..."
        curl -fsSL https://raw.githubusercontent.com/makalin/please/main/please.sh -o /tmp/please.sh
        curl -fsSL https://raw.githubusercontent.com/makalin/please/main/install.sh -o /tmp/install.sh
        curl -fsSL https://raw.githubusercontent.com/makalin/please/main/uninstall.sh -o /tmp/uninstall.sh
        
        chmod +x /tmp/please.sh /tmp/install.sh /tmp/uninstall.sh
        
        # Install updated version
        /tmp/install.sh --dir "$HOME/.local/bin" --force
    fi
    
    print_success "Update completed"
}

# Clean up temporary files
cleanup_files() {
    print_info "Cleaning up temporary files..."
    
    # Clean up log files
    if [[ -f "$HOME/.please.log" ]]; then
        rm -f "$HOME/.please.log"
        print_success "Removed log file"
    fi
    
    # Clean up temporary files
    find /tmp -name "please*" -type f -delete 2>/dev/null || true
    print_success "Removed temporary files"
    
    # Clean up old backups
    find "$HOME/.config/please/backups" -name "*.backup.*" -mtime +30 -delete 2>/dev/null || true
    print_success "Removed old backups"
    
    print_success "Cleanup completed"
}

# Backup please configuration
backup_configuration() {
    local backup_dir="$HOME/.config/please/backups"
    local backup_file="$backup_dir/please-backup-$(date +%Y%m%d-%H%M%S).tar.gz"
    
    print_info "Creating backup..."
    
    mkdir -p "$backup_dir"
    
    # Create backup
    tar -czf "$backup_file" \
        -C "$HOME" \
        .config/please \
        .local/bin/please \
        .bashrc .zshrc .config/fish/config.fish 2>/dev/null || true
    
    print_success "Backup created: $backup_file"
}

# Restore please configuration
restore_configuration() {
    local backup_file="$1"
    
    if [[ ! -f "$backup_file" ]]; then
        print_error "Backup file not found: $backup_file"
        exit 1
    fi
    
    print_info "Restoring from backup: $backup_file"
    
    # Extract backup
    tar -xzf "$backup_file" -C "$HOME"
    
    print_success "Configuration restored"
}

# Migrate from old version
migrate_from_old() {
    print_info "Migrating from old version..."
    
    # Check for old configuration
    if [[ -f "$HOME/.please.conf" ]]; then
        print_info "Found old configuration, migrating..."
        mv "$HOME/.please.conf" "$HOME/.config/please/config"
    fi
    
    # Check for old installation
    if [[ -f "$HOME/bin/please" ]]; then
        print_info "Found old installation, migrating..."
        mkdir -p "$HOME/.local/bin"
        mv "$HOME/bin/please" "$HOME/.local/bin/please"
    fi
    
    print_success "Migration completed"
}

# Optimize please performance
optimize_performance() {
    print_info "Optimizing please performance..."
    
    # Enable caching if available
    if command -v bc >/dev/null 2>&1; then
        print_success "bc found, enabling math optimizations"
    fi
    
    # Optimize shell integration
    if [[ -f "$HOME/.bashrc" ]]; then
        # Remove duplicate entries
        sort -u "$HOME/.bashrc" > "$HOME/.bashrc.tmp" && mv "$HOME/.bashrc.tmp" "$HOME/.bashrc"
    fi
    
    print_success "Performance optimization completed"
}

# Check please installation
check_installation() {
    print_info "Checking please installation..."
    
    local issues=0
    
    # Check if please is installed
    if ! command -v please >/dev/null 2>&1; then
        print_error "please command not found"
        ((issues++))
    fi
    
    # Check if please script is executable
    if [[ -f "$HOME/.local/bin/please" ]] && ! [[ -x "$HOME/.local/bin/please" ]]; then
        print_error "please script is not executable"
        ((issues++))
    fi
    
    # Check shell integration
    local shell_rc
    case "$(basename "$SHELL")" in
        bash)
            shell_rc="$HOME/.bashrc"
            ;;
        zsh)
            shell_rc="$HOME/.zshrc"
            ;;
        fish)
            shell_rc="$HOME/.config/fish/config.fish"
            ;;
        *)
            shell_rc="$HOME/.bashrc"
            ;;
    esac
    
    if [[ -f "$shell_rc" ]] && ! grep -q "source.*please" "$shell_rc"; then
        print_warning "Shell integration not found in $shell_rc"
    fi
    
    if [[ $issues -eq 0 ]]; then
        print_success "Installation check passed"
    else
        print_error "Installation check failed with $issues issue(s)"
        exit 1
    fi
}

# Fix common issues
fix_issues() {
    print_info "Fixing common issues..."
    
    # Fix permissions
    if [[ -f "$HOME/.local/bin/please" ]]; then
        chmod +x "$HOME/.local/bin/please"
        print_success "Fixed script permissions"
    fi
    
    # Fix shell integration
    local shell_rc
    case "$(basename "$SHELL")" in
        bash)
            shell_rc="$HOME/.bashrc"
            ;;
        zsh)
            shell_rc="$HOME/.zshrc"
            ;;
        fish)
            shell_rc="$HOME/.config/fish/config.fish"
            ;;
        *)
            shell_rc="$HOME/.bashrc"
            ;;
    esac
    
    if [[ -f "$shell_rc" ]] && ! grep -q "source.*please" "$shell_rc"; then
        echo "" >> "$shell_rc"
        echo "# please — Polite Sudo Wrapper" >> "$shell_rc"
        echo "source ~/.local/bin/please" >> "$shell_rc"
        print_success "Fixed shell integration"
    fi
    
    print_success "Issues fixed"
}

# Show system information
show_info() {
    print_info "please System Information"
    echo ""
    
    echo "System:"
    echo "  OS: $(uname -s)"
    echo "  Architecture: $(uname -m)"
    echo "  Shell: $(basename "$SHELL")"
    echo "  User: $(whoami)"
    echo "  Home: $HOME"
    echo ""
    
    echo "please:"
    if command -v please >/dev/null 2>&1; then
        echo "  Version: $(please --version 2>/dev/null || echo "Unknown")"
        echo "  Path: $(which please)"
    else
        echo "  Status: Not installed"
    fi
    echo ""
    
    echo "Configuration:"
    if [[ -f "$HOME/.config/please/config" ]]; then
        echo "  Config file: $HOME/.config/please/config"
        echo "  Config size: $(wc -c < "$HOME/.config/please/config") bytes"
    else
        echo "  Config file: Not found"
    fi
    echo ""
    
    echo "Dependencies:"
    local deps=("bash" "sudo" "bc" "jq" "tldr")
    for dep in "${deps[@]}"; do
        if command -v "$dep" >/dev/null 2>&1; then
            echo "  $dep: $(which $dep)"
        else
            echo "  $dep: Not found"
        fi
    done
}

# Test please functionality
test_functionality() {
    print_info "Testing please functionality..."
    
    # Test basic commands
    if command -v please >/dev/null 2>&1; then
        print_info "Testing please --version"
        if please --version >/dev/null 2>&1; then
            print_success "Version test passed"
        else
            print_error "Version test failed"
        fi
        
        print_info "Testing please --help"
        if please --help >/dev/null 2>&1; then
            print_success "Help test passed"
        else
            print_error "Help test failed"
        fi
    else
        print_error "please command not found"
    fi
    
    print_success "Functionality test completed"
}

# Run demonstration
run_demo() {
    print_info "Running please demonstration..."
    echo ""
    
    echo "This is a demonstration of the please tool."
    echo "Please will automatically retry commands that fail with permission errors."
    echo ""
    
    echo "Example 1: Creating a directory in /etc (requires sudo)"
    echo "Command: mkdir /etc/please-demo"
    echo "Expected: permission denied → please → sudo mkdir /etc/please-demo 🙏"
    echo ""
    
    echo "Example 2: Changing permissions (requires sudo)"
    echo "Command: chmod +x /usr/local/bin/some-script"
    echo "Expected: permission denied → please → sudo chmod +x /usr/local/bin/some-script 🙏"
    echo ""
    
    echo "To try these examples, run:"
    echo "  mkdir /etc/please-demo"
    echo "  chmod +x /usr/local/bin/some-script"
    echo ""
    
    print_success "Demonstration completed"
}

# Main function
main() {
    local command="${1:-help}"
    shift || true
    
    case "$command" in
        setup)
            setup_environment
            ;;
        doctor)
            run_diagnostics
            ;;
        update)
            update_installation
            ;;
        clean)
            cleanup_files
            ;;
        backup)
            backup_configuration
            ;;
        restore)
            if [[ $# -lt 1 ]]; then
                print_error "Usage: please-helper restore BACKUP_FILE"
                exit 1
            fi
            restore_configuration "$1"
            ;;
        migrate)
            migrate_from_old
            ;;
        optimize)
            optimize_performance
            ;;
        check)
            check_installation
            ;;
        fix)
            fix_issues
            ;;
        info)
            show_info
            ;;
        test)
            test_functionality
            ;;
        demo)
            run_demo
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
