#!/bin/bash
# please — Installation Script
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
FORCE="${FORCE:-0}"
SYSTEM_WIDE="${SYSTEM_WIDE:-0}"

# Print colored output
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }

# Show help
show_help() {
    cat << 'EOF'
please — Installation Script

USAGE:
    ./install.sh [OPTIONS]

OPTIONS:
    -h, --help          Show this help message
    -d, --dir DIR       Installation directory (default: ~/.local/bin)
    -r, --rc FILE       Shell RC file (default: auto-detect)
    -f, --force         Force installation (overwrite existing)
    -s, --system        System-wide installation (requires sudo)
    -v, --verbose       Verbose output

EXAMPLES:
    ./install.sh                    # Install to ~/.local/bin
    ./install.sh -d /usr/local/bin  # Install to /usr/local/bin
    ./install.sh -s                 # System-wide installation
    ./install.sh -f                 # Force overwrite existing installation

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

# Check if please is already installed
check_existing() {
    local install_path="$1"
    
    if [[ -f "$install_path" ]]; then
        if [[ "$FORCE" == "1" ]]; then
            print_warning "Overwriting existing installation at $install_path"
            return 0
        else
            print_error "please is already installed at $install_path"
            print_info "Use -f/--force to overwrite, or uninstall first"
            exit 1
        fi
    fi
}

# Install please script
install_script() {
    local install_path="$1"
    local script_dir
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    local script_file="$script_dir/please.sh"
    
    if [[ ! -f "$script_file" ]]; then
        print_error "please.sh not found in $script_dir"
        exit 1
    fi
    
    print_info "Installing please to $install_path"
    
    # Create directory if it doesn't exist
    mkdir -p "$(dirname "$install_path")"
    
    # Copy the script
    cp "$script_file" "$install_path"
    chmod +x "$install_path"
    
    print_success "please script installed successfully"
}

# Add to shell RC
add_to_shell_rc() {
    local rc_file="$1"
    local install_path="$2"
    local source_line="source $install_path"
    
    # Check if already added
    if [[ -f "$rc_file" ]] && grep -q "source.*please" "$rc_file"; then
        if [[ "$FORCE" == "1" ]]; then
            print_warning "Removing existing please configuration from $rc_file"
            sed -i.bak '/source.*please/d' "$rc_file"
        else
            print_warning "please configuration already exists in $rc_file"
            return 0
        fi
    fi
    
    print_info "Adding please to $rc_file"
    
    # Create RC file if it doesn't exist
    mkdir -p "$(dirname "$rc_file")"
    touch "$rc_file"
    
    # Add configuration
    {
        echo ""
        echo "# please — Polite Sudo Wrapper"
        echo "# Added by install.sh on $(date)"
        echo "$source_line"
    } >> "$rc_file"
    
    print_success "please added to shell configuration"
}

# System-wide installation
install_system_wide() {
    local install_path="/usr/local/bin/please"
    local profile_dir="/etc/profile.d"
    local profile_file="$profile_dir/please.sh"
    
    print_info "Installing please system-wide"
    
    # Check if running as root
    if [[ "$EUID" -ne 0 ]]; then
        print_error "System-wide installation requires root privileges"
        print_info "Please run: sudo $0 -s"
        exit 1
    fi
    
    # Install script
    install_script "$install_path"
    
    # Create profile.d script
    print_info "Creating system-wide profile script"
    mkdir -p "$profile_dir"
    cat > "$profile_file" << EOF
#!/bin/bash
# please — System-wide configuration
# This file is sourced by /etc/profile

if [[ -f "$install_path" ]]; then
    source "$install_path"
fi
EOF
    chmod +x "$profile_file"
    
    print_success "System-wide installation completed"
    print_info "Users need to log out and back in, or run: source $profile_file"
}

# Test installation
test_installation() {
    local install_path="$1"
    
    print_info "Testing installation..."
    
    if [[ -x "$install_path" ]]; then
        print_success "please script is executable"
    else
        print_error "please script is not executable"
        return 1
    fi
    
    # Test help command
    if "$install_path" help >/dev/null 2>&1; then
        print_success "please help command works"
    else
        print_error "please help command failed"
        return 1
    fi
    
    print_success "Installation test passed"
}

# Main installation function
main() {
    local install_path
    local rc_file
    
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
            -f|--force)
                FORCE=1
                shift
                ;;
            -s|--system)
                SYSTEM_WIDE=1
                shift
                ;;
            -v|--verbose)
                set -x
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
    if [[ -z "$INSTALL_DIR" ]]; then
        if [[ "$SYSTEM_WIDE" == "1" ]]; then
            INSTALL_DIR="/usr/local/bin"
        else
            INSTALL_DIR="$HOME/.local/bin"
        fi
    fi
    
    if [[ -z "$SHELL_RC" ]]; then
        SHELL_RC=$(detect_shell_rc)
    fi
    
    install_path="$INSTALL_DIR/please"
    
    print_info "Installing please..."
    print_info "Install directory: $INSTALL_DIR"
    print_info "Shell RC file: $SHELL_RC"
    
    # Check existing installation
    check_existing "$install_path"
    
    # Install
    if [[ "$SYSTEM_WIDE" == "1" ]]; then
        install_system_wide
    else
        install_script "$install_path"
        add_to_shell_rc "$SHELL_RC" "$install_path"
    fi
    
    # Test installation
    test_installation "$install_path"
    
    print_success "Installation completed successfully!"
    print_info "Please restart your shell or run: source $SHELL_RC"
    print_info "Then try: mkdir /etc/test-please (should trigger please)"
}

# Run main function
main "$@"
