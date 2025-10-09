#!/bin/bash
# please — Uninstallation Script
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Default values
INSTALL_DIR="${INSTALL_DIR:-}"
SHELL_RC="${SHELL_RC:-}"
SYSTEM_WIDE="${SYSTEM_WIDE:-0}"
VERBOSE="${VERBOSE:-0}"

# Print colored output
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }

# Show help
show_help() {
    cat << 'EOF'
please — Uninstallation Script

USAGE:
    ./uninstall.sh [OPTIONS]

OPTIONS:
    -h, --help          Show this help message
    -d, --dir DIR       Installation directory to remove from
    -r, --rc FILE       Shell RC file to clean
    -s, --system        Uninstall system-wide installation
    -v, --verbose       Verbose output
    -y, --yes           Skip confirmation prompts

EXAMPLES:
    ./uninstall.sh                    # Uninstall from ~/.local/bin
    ./uninstall.sh -d /usr/local/bin  # Uninstall from /usr/local/bin
    ./uninstall.sh -s                 # Uninstall system-wide installation
    ./uninstall.sh -y                 # Skip confirmation prompts

For more information, see: https://github.com/makalin/please
EOF
}

# Detect shell and RC file
detect_shell_rc() {
    local shell_name
    shell_name=$(basename "$SHELL")
    
    case "$shell_name" in
        bash)
            if [[ -f "$HOME/.bashrc" ]]; then
                echo "$HOME/.bashrc"
            elif [[ -f "$HOME/.bash_profile" ]]; then
                echo "$HOME/.bash_profile"
            else
                echo "$HOME/.bashrc"
            fi
            ;;
        zsh)
            if [[ -f "$HOME/.zshrc" ]]; then
                echo "$HOME/.zshrc"
            elif [[ -f "$HOME/.zprofile" ]]; then
                echo "$HOME/.zprofile"
            else
                echo "$HOME/.zshrc"
            fi
            ;;
        fish)
            if [[ -d "$HOME/.config/fish" ]]; then
                echo "$HOME/.config/fish/config.fish"
            else
                echo "$HOME/.config/fish/config.fish"
            fi
            ;;
        *)
            echo "$HOME/.bashrc"
            ;;
    esac
}

# Find please installations
find_installations() {
    local installations=()
    
    # Common installation locations
    local locations=(
        "$HOME/.local/bin/please"
        "/usr/local/bin/please"
        "/usr/bin/please"
        "$HOME/bin/please"
    )
    
    for location in "${locations[@]}"; do
        if [[ -f "$location" ]]; then
            installations+=("$location")
        fi
    done
    
    # Search in PATH
    if command -v please >/dev/null 2>&1; then
        local please_path
        please_path=$(command -v please)
        if [[ -f "$please_path" ]]; then
            installations+=("$please_path")
        fi
    fi
    
    # Remove duplicates
    printf '%s\n' "${installations[@]}" | sort -u
}

# Remove please script
remove_script() {
    local install_path="$1"
    
    if [[ -f "$install_path" ]]; then
        print_info "Removing please script from $install_path"
        rm -f "$install_path"
        print_success "please script removed"
        return 0
    else
        print_warning "please script not found at $install_path"
        return 1
    fi
}

# Clean shell RC file
clean_shell_rc() {
    local rc_file="$1"
    
    if [[ ! -f "$rc_file" ]]; then
        print_warning "Shell RC file not found: $rc_file"
        return 0
    fi
    
    # Check if please configuration exists
    if grep -q "source.*please" "$rc_file"; then
        print_info "Removing please configuration from $rc_file"
        
        # Create backup
        cp "$rc_file" "${rc_file}.please-backup-$(date +%Y%m%d-%H%M%S)"
        
        # Remove please lines
        sed -i.tmp '/source.*please/d' "$rc_file"
        sed -i.tmp '/# please/d' "$rc_file"
        sed -i.tmp '/# Added by install.sh/d' "$rc_file"
        
        # Clean up empty lines at the end
        sed -i.tmp '/^$/N;/^\n$/d' "$rc_file"
        
        # Remove temporary file
        rm -f "${rc_file}.tmp"
        
        print_success "please configuration removed from $rc_file"
        print_info "Backup created: ${rc_file}.please-backup-*"
    else
        print_warning "No please configuration found in $rc_file"
    fi
}

# Remove system-wide installation
remove_system_wide() {
    local install_path="/usr/local/bin/please"
    local profile_file="/etc/profile.d/please.sh"
    
    print_info "Removing system-wide please installation"
    
    # Check if running as root
    if [[ "$EUID" -ne 0 ]]; then
        print_error "System-wide uninstallation requires root privileges"
        print_info "Please run: sudo $0 -s"
        exit 1
    fi
    
    # Remove script
    remove_script "$install_path"
    
    # Remove profile.d script
    if [[ -f "$profile_file" ]]; then
        print_info "Removing system-wide profile script"
        rm -f "$profile_file"
        print_success "System-wide profile script removed"
    fi
    
    print_success "System-wide uninstallation completed"
}

# Confirm uninstallation
confirm_uninstall() {
    local installations=("$@")
    
    if [[ "${YES:-0}" == "1" ]]; then
        return 0
    fi
    
    print_warning "This will remove please from the following locations:"
    for install in "${installations[@]}"; do
        echo "  • $install"
    done
    
    if [[ -n "${SHELL_RC:-}" ]]; then
        echo "  • Shell RC file: $SHELL_RC"
    fi
    
    echo ""
    read -p "Are you sure you want to continue? [y/N]: " -r
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Uninstallation cancelled"
        exit 0
    fi
}

# Test uninstallation
test_uninstallation() {
    print_info "Testing uninstallation..."
    
    # Check if please command still exists
    if command -v please >/dev/null 2>&1; then
        print_warning "please command still found in PATH"
        print_info "You may need to restart your shell or run: hash -r"
    else
        print_success "please command no longer found in PATH"
    fi
    
    print_success "Uninstallation test completed"
}

# Main uninstallation function
main() {
    local installations=()
    local removed_count=0
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -d|--dir)
                INSTALL_DIR="$2"
                shift 2
                ;;
            -r|--rc)
                SHELL_RC="$2"
                shift 2
                ;;
            -s|--system)
                SYSTEM_WIDE=1
                shift
                ;;
            -v|--verbose)
                VERBOSE=1
                set -x
                shift
                ;;
            -y|--yes)
                YES=1
                shift
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Set defaults
    if [[ -z "$SHELL_RC" ]]; then
        SHELL_RC=$(detect_shell_rc)
    fi
    
    print_info "Uninstalling please..."
    
    if [[ "$SYSTEM_WIDE" == "1" ]]; then
        remove_system_wide
        print_success "System-wide uninstallation completed!"
        exit 0
    fi
    
    # Find installations
    if [[ -n "${INSTALL_DIR:-}" ]]; then
        installations=("$INSTALL_DIR/please")
    else
        mapfile -t installations < <(find_installations)
    fi
    
    if [[ ${#installations[@]} -eq 0 ]]; then
        print_warning "No please installations found"
        exit 0
    fi
    
    # Confirm uninstallation
    confirm_uninstall "${installations[@]}"
    
    # Remove scripts
    for install in "${installations[@]}"; do
        if remove_script "$install"; then
            ((removed_count++))
        fi
    done
    
    # Clean shell RC
    clean_shell_rc "$SHELL_RC"
    
    # Test uninstallation
    test_uninstallation
    
    if [[ $removed_count -gt 0 ]]; then
        print_success "Uninstallation completed successfully!"
        print_info "Removed $removed_count please installation(s)"
        print_info "Please restart your shell to complete the uninstallation"
    else
        print_warning "No please installations were removed"
    fi
}

# Run main function
main "$@"
