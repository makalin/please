#!/bin/bash
# please — Polite Sudo Wrapper
# Auto-retry previous command with sudo on permission errors
# MIT © Mehmet T. AKALIN

# Configuration
PLEASE_COOLDOWN="${PLEASE_COOLDOWN:-1}"
PLEASE_TEACH="${PLEASE_TEACH:-0}"
PLEASE_LOG="${PLEASE_LOG:-}"

# Main please function
please() {
    local code="${1:-$?}"
    
    # Only retry if we have a last command and it was a permission error
    if [[ $code -ne 0 && -n "${PLEASE_LAST_CMD:-}" && "${PLEASE_REASON:-}" == "perm" ]]; then
        echo "please: retrying with sudo in ${PLEASE_COOLDOWN}s… (Ctrl+C to cancel)  🙏"
        
        # Log the retry if logging is enabled
        if [[ -n "$PLEASE_LOG" ]]; then
            echo "$(date): Retrying: $PLEASE_LAST_CMD" >> "$PLEASE_LOG"
        fi
        
        sleep "$PLEASE_COOLDOWN"
        
        # Execute with sudo
        sudo bash -lc "${PLEASE_LAST_CMD}"
        local ret=$?
        
        # Show teach mode tips if enabled
        if [[ "$PLEASE_TEACH" == "1" ]] && command -v tldr >/dev/null 2>&1; then
            echo ""
            echo "💡 Sudo tips:"
            tldr sudo 2>/dev/null | head -10 || echo "  Run 'tldr sudo' for more tips"
        fi
        
        return $ret
    fi
    
    return $code
}

# Trap function to capture command and exit code
__please_trap() {
    local cmd="$1" 
    local rc="$2"
    
    # Store the last command
    PLEASE_LAST_CMD="$cmd"
    
    # Check if this was a permission error
    if [[ $rc -ne 0 && "$(__please_is_perm_error "$rc" "$cmd")" == "yes" ]]; then
        PLEASE_REASON="perm"
    else
        PLEASE_REASON=""
    fi
}

# Check if exit code indicates permission error
__please_is_perm_error() {
    local rc="$1" 
    local cmd="$2"
    
    # Exit code 126: Permission denied or command is not an executable
    [[ "$rc" -eq 126 ]] && echo yes && return
    
    # Exit code 13: Permission denied (EACCES)
    [[ "$rc" -eq 13 ]] && echo yes && return
    
    # Check for common permission error patterns in stderr
    if [[ -n "${PLEASE_LAST_STDERR:-}" ]]; then
        case "$PLEASE_LAST_STDERR" in
            *"Permission denied"*) echo yes && return ;;
            *"permission denied"*) echo yes && return ;;
            *"Operation not permitted"*) echo yes && return ;;
            *"operation not permitted"*) echo yes && return ;;
            *"Access denied"*) echo yes && return ;;
            *"access denied"*) echo yes && return ;;
        esac
    fi
    
    # Check if command looks like it needs sudo (common patterns)
    case "$cmd" in
        *"/etc/"*) echo yes && return ;;
        *"/usr/local/"*) echo yes && return ;;
        *"/var/"*) echo yes && return ;;
        *"chmod"*) echo yes && return ;;
        *"chown"*) echo yes && return ;;
        *"mount"*) echo yes && return ;;
        *"umount"*) echo yes && return ;;
        *"systemctl"*) echo yes && return ;;
        *"service"*) echo yes && return ;;
    esac
    
    echo no
}

# Enhanced trap that captures stderr for better detection
__please_enhanced_trap() {
    local cmd="$1"
    local rc="$2"
    
    PLEASE_LAST_CMD="$cmd"
    
    if [[ $rc -ne 0 ]]; then
        # Try to capture stderr from the last command
        # This is a best-effort approach
        if [[ -n "${PLEASE_LAST_STDERR:-}" ]]; then
            if __please_is_perm_error "$rc" "$cmd"; then
                PLEASE_REASON="perm"
            else
                PLEASE_REASON=""
            fi
        else
            # Fallback to basic detection
            if __please_is_perm_error "$rc" "$cmd"; then
                PLEASE_REASON="perm"
            else
                PLEASE_REASON=""
            fi
        fi
    else
        PLEASE_REASON=""
    fi
}

# Setup the trap
if [[ "${BASH_VERSION%%.*}" -ge 4 ]]; then
    # Use enhanced trap for Bash 4+
    trap '__please_enhanced_trap "${BASH_COMMAND}" "$?"' DEBUG
else
    # Fallback for older Bash versions
    trap '__please_trap "${BASH_COMMAND}" "$?"' DEBUG
fi

# Export functions for use in other shells
export -f please __please_trap __please_is_perm_error __please_enhanced_trap

# Show help if run directly
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    case "${1:-}" in
        -h|--help|help)
            cat << 'EOF'
please — Polite Sudo Wrapper

USAGE:
    please [exit_code]    # Retry last command with sudo if it was a permission error
    please help          # Show this help

FEATURES:
    • Auto-retry previous command with sudo on permission errors
    • 1-second cooldown (configurable via PLEASE_COOLDOWN)
    • Minimal, friendly feedback with 🙏
    • Optional teach-mode tips (set PLEASE_TEACH=1)
    • Optional logging (set PLEASE_LOG=/path/to/log)

CONFIGURATION:
    export PLEASE_COOLDOWN=1     # seconds (default 1)
    export PLEASE_TEACH=1        # enable tldr hints
    export PLEASE_LOG=~/.please  # optional log file

EXAMPLES:
    mkdir /etc/foo
    # -> permission denied → please → sudo mkdir /etc/foo  🙏
    
    chmod +x /usr/local/bin/tool
    # -> permission denied → please → sudo chmod +x /usr/local/bin/tool  🙏

For more information, see: https://github.com/makalin/please
EOF
            exit 0
            ;;
        -v|--version|version)
            echo "please v1.0.0"
            exit 0
            ;;
        *)
            # Run the please function with the provided exit code
            please "$@"
            ;;
    esac
fi
