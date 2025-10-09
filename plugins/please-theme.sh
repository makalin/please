#!/bin/bash
# please-theme — Theme Plugin
# MIT © Mehmet T. AKALIN

# Plugin configuration
PLUGIN_NAME="please-theme"
PLUGIN_VERSION="1.0.0"
PLUGIN_DESCRIPTION="Theme plugin for please"

# Theme settings
THEME_ENABLED="${PLEASE_THEME:-0}"
THEME_NAME="${PLEASE_THEME_NAME:-default}"
THEME_DIR="${PLEASE_THEME_DIR:-$HOME/.config/please/themes}"

# Color themes
declare -A THEMES=(
    ["default"]="BLUE GREEN YELLOW RED"
    ["dark"]="CYAN GREEN YELLOW RED"
    ["light"]="BLUE GREEN YELLOW RED"
    ["colorful"]="MAGENTA GREEN YELLOW RED"
    ["minimal"]="WHITE WHITE WHITE WHITE"
    ["retro"]="CYAN GREEN YELLOW RED"
    ["neon"]="CYAN GREEN YELLOW RED"
    ["monochrome"]="WHITE WHITE WHITE WHITE"
)

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
MAGENTA='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Load theme
load_theme() {
    local theme_name="${1:-$THEME_NAME}"
    
    if [[ "$THEME_ENABLED" != "1" ]]; then
        return 0
    fi
    
    # Check if theme exists
    if [[ ! -d "$THEME_DIR/$theme_name" ]]; then
        echo "Theme '$theme_name' not found, using default"
        theme_name="default"
    fi
    
    # Load theme colors
    if [[ -f "$THEME_DIR/$theme_name/colors" ]]; then
        source "$THEME_DIR/$theme_name/colors"
    else
        # Use built-in theme
        case "$theme_name" in
            "dark")
                export PLEASE_COLOR_INFO="$CYAN"
                export PLEASE_COLOR_SUCCESS="$GREEN"
                export PLEASE_COLOR_WARNING="$YELLOW"
                export PLEASE_COLOR_ERROR="$RED"
                ;;
            "light")
                export PLEASE_COLOR_INFO="$BLUE"
                export PLEASE_COLOR_SUCCESS="$GREEN"
                export PLEASE_COLOR_WARNING="$YELLOW"
                export PLEASE_COLOR_ERROR="$RED"
                ;;
            "colorful")
                export PLEASE_COLOR_INFO="$MAGENTA"
                export PLEASE_COLOR_SUCCESS="$GREEN"
                export PLEASE_COLOR_WARNING="$YELLOW"
                export PLEASE_COLOR_ERROR="$RED"
                ;;
            "minimal")
                export PLEASE_COLOR_INFO="$WHITE"
                export PLEASE_COLOR_SUCCESS="$WHITE"
                export PLEASE_COLOR_WARNING="$WHITE"
                export PLEASE_COLOR_ERROR="$WHITE"
                ;;
            "retro")
                export PLEASE_COLOR_INFO="$CYAN"
                export PLEASE_COLOR_SUCCESS="$GREEN"
                export PLEASE_COLOR_WARNING="$YELLOW"
                export PLEASE_COLOR_ERROR="$RED"
                ;;
            "neon")
                export PLEASE_COLOR_INFO="$CYAN"
                export PLEASE_COLOR_SUCCESS="$GREEN"
                export PLEASE_COLOR_WARNING="$YELLOW"
                export PLEASE_COLOR_ERROR="$RED"
                ;;
            "monochrome")
                export PLEASE_COLOR_INFO="$WHITE"
                export PLEASE_COLOR_SUCCESS="$WHITE"
                export PLEASE_COLOR_WARNING="$WHITE"
                export PLEASE_COLOR_ERROR="$WHITE"
                ;;
            *)
                export PLEASE_COLOR_INFO="$BLUE"
                export PLEASE_COLOR_SUCCESS="$GREEN"
                export PLEASE_COLOR_WARNING="$YELLOW"
                export PLEASE_COLOR_ERROR="$RED"
                ;;
        esac
    fi
    
    # Load theme icons
    if [[ -f "$THEME_DIR/$theme_name/icons" ]]; then
        source "$THEME_DIR/$theme_name/icons"
    else
        # Use default icons
        export PLEASE_ICON_INFO="ℹ"
        export PLEASE_ICON_SUCCESS="✓"
        export PLEASE_ICON_WARNING="⚠"
        export PLEASE_ICON_ERROR="✗"
    fi
    
    # Load theme messages
    if [[ -f "$THEME_DIR/$theme_name/messages" ]]; then
        source "$THEME_DIR/$theme_name/messages"
    else
        # Use default messages
        export PLEASE_MSG_RETRY="retrying with sudo in"
        export PLEASE_MSG_SUCCESS="Command executed successfully"
        export PLEASE_MSG_ERROR="Command failed"
        export PLEASE_MSG_WARNING="Warning: Please check the command"
    fi
}

# Create theme
create_theme() {
    local theme_name="$1"
    local theme_dir="$THEME_DIR/$theme_name"
    
    if [[ -z "$theme_name" ]]; then
        echo "Usage: create_theme THEME_NAME"
        return 1
    fi
    
    # Create theme directory
    mkdir -p "$theme_dir"
    
    # Create colors file
    cat > "$theme_dir/colors" << EOF
# Theme: $theme_name
# Generated on $(date)

export PLEASE_COLOR_INFO="\$BLUE"
export PLEASE_COLOR_SUCCESS="\$GREEN"
export PLEASE_COLOR_WARNING="\$YELLOW"
export PLEASE_COLOR_ERROR="\$RED"
EOF
    
    # Create icons file
    cat > "$theme_dir/icons" << EOF
# Theme: $theme_name
# Generated on $(date)

export PLEASE_ICON_INFO="ℹ"
export PLEASE_ICON_SUCCESS="✓"
export PLEASE_ICON_WARNING="⚠"
export PLEASE_ICON_ERROR="✗"
EOF
    
    # Create messages file
    cat > "$theme_dir/messages" << EOF
# Theme: $theme_name
# Generated on $(date)

export PLEASE_MSG_RETRY="retrying with sudo in"
export PLEASE_MSG_SUCCESS="Command executed successfully"
export PLEASE_MSG_ERROR="Command failed"
export PLEASE_MSG_WARNING="Warning: Please check the command"
EOF
    
    echo "Theme '$theme_name' created in $theme_dir"
}

# List available themes
list_themes() {
    echo "Available themes:"
    
    # Built-in themes
    echo "Built-in themes:"
    for theme in "${!THEMES[@]}"; do
        echo "  $theme"
    done
    
    # Custom themes
    if [[ -d "$THEME_DIR" ]]; then
        echo "Custom themes:"
        for theme in "$THEME_DIR"/*; do
            if [[ -d "$theme" ]]; then
                echo "  $(basename "$theme")"
            fi
        done
    fi
}

# Apply theme
apply_theme() {
    local theme_name="$1"
    
    if [[ -z "$theme_name" ]]; then
        echo "Usage: apply_theme THEME_NAME"
        return 1
    fi
    
    load_theme "$theme_name"
    export PLEASE_THEME_NAME="$theme_name"
    
    echo "Theme '$theme_name' applied"
}

# Plugin initialization
plugin_init() {
    if [[ "$THEME_ENABLED" == "1" ]]; then
        load_theme "$THEME_NAME"
    fi
    echo "Theme plugin initialized"
}

# Plugin cleanup
plugin_cleanup() {
    echo "Theme plugin cleaned up"
}

# Export functions
export -f load_theme create_theme list_themes apply_theme
