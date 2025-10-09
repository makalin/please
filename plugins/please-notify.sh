#!/bin/bash
# please-notify — Desktop Notification Plugin
# MIT © Mehmet T. AKALIN

# Plugin configuration
PLUGIN_NAME="please-notify"
PLUGIN_VERSION="1.0.0"
PLUGIN_DESCRIPTION="Desktop notification plugin for please"

# Notification settings
NOTIFY_ENABLED="${PLEASE_NOTIFY:-0}"
NOTIFY_TITLE="${PLEASE_NOTIFY_TITLE:-please}"
NOTIFY_ICON="${PLEASE_NOTIFY_ICON:-}"
NOTIFY_DURATION="${PLEASE_NOTIFY_DURATION:-5000}"

# Send notification function
send_notification() {
    local title="$1"
    local message="$2"
    local urgency="${3:-normal}"
    
    if [[ "$NOTIFY_ENABLED" != "1" ]]; then
        return 0
    fi
    
    # Try different notification systems
    if command -v notify-send >/dev/null 2>&1; then
        # Linux with libnotify
        notify-send -u "$urgency" -t "$NOTIFY_DURATION" "$title" "$message" 2>/dev/null || true
    elif command -v osascript >/dev/null 2>&1; then
        # macOS with AppleScript
        osascript -e "display notification \"$message\" with title \"$title\"" 2>/dev/null || true
    elif command -v growlnotify >/dev/null 2>&1; then
        # macOS with Growl
        growlnotify -t "$title" -m "$message" 2>/dev/null || true
    elif command -v kdialog >/dev/null 2>&1; then
        # KDE
        kdialog --title "$title" --passivepopup "$message" "$NOTIFY_DURATION" 2>/dev/null || true
    elif command -v zenity >/dev/null 2>&1; then
        # GNOME
        zenity --notification --text="$title: $message" 2>/dev/null || true
    fi
}

# Send success notification
send_success_notification() {
    local message="${1:-Command executed successfully}"
    send_notification "$NOTIFY_TITLE" "$message" "normal"
}

# Send error notification
send_error_notification() {
    local message="${1:-Command failed}"
    send_notification "$NOTIFY_TITLE" "$message" "critical"
}

# Send retry notification
send_retry_notification() {
    local message="${1:-Retrying with sudo}"
    send_notification "$NOTIFY_TITLE" "$message" "normal"
}

# Send warning notification
send_warning_notification() {
    local message="${1:-Warning: Please check the command}"
    send_notification "$NOTIFY_TITLE" "$message" "normal"
}

# Send info notification
send_info_notification() {
    local message="${1:-Information}"
    send_notification "$NOTIFY_TITLE" "$message" "normal"
}

# Plugin initialization
plugin_init() {
    echo "Notification plugin initialized"
}

# Plugin cleanup
plugin_cleanup() {
    echo "Notification plugin cleaned up"
}

# Export functions
export -f send_success_notification send_error_notification send_retry_notification send_warning_notification send_info_notification
