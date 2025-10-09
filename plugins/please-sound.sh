#!/bin/bash
# please-sound — Sound Notification Plugin
# MIT © Mehmet T. AKALIN

# Plugin configuration
PLUGIN_NAME="please-sound"
PLUGIN_VERSION="1.0.0"
PLUGIN_DESCRIPTION="Sound notification plugin for please"

# Sound settings
SOUND_ENABLED="${PLEASE_SOUND:-0}"
SOUND_SUCCESS="${PLEASE_SOUND_SUCCESS:-}"
SOUND_ERROR="${PLEASE_SOUND_ERROR:-}"
SOUND_RETRY="${PLEASE_SOUND_RETRY:-}"

# Default sounds (system sounds)
DEFAULT_SUCCESS_SOUND="Glass"
DEFAULT_ERROR_SOUND="Basso"
DEFAULT_RETRY_SOUND="Ping"

# Play sound function
play_sound() {
    local sound_type="$1"
    local sound_file="$2"
    
    if [[ "$SOUND_ENABLED" != "1" ]]; then
        return 0
    fi
    
    # Try different sound players
    if command -v afplay >/dev/null 2>&1; then
        # macOS
        afplay "$sound_file" 2>/dev/null || true
    elif command -v paplay >/dev/null 2>&1; then
        # Linux with PulseAudio
        paplay "$sound_file" 2>/dev/null || true
    elif command -v aplay >/dev/null 2>&1; then
        # Linux with ALSA
        aplay "$sound_file" 2>/dev/null || true
    elif command -v say >/dev/null 2>&1; then
        # macOS text-to-speech
        case "$sound_type" in
            success)
                say "Success" 2>/dev/null || true
                ;;
            error)
                say "Error" 2>/dev/null || true
                ;;
            retry)
                say "Retrying" 2>/dev/null || true
                ;;
        esac
    elif command -v espeak >/dev/null 2>&1; then
        # Linux text-to-speech
        case "$sound_type" in
            success)
                espeak "Success" 2>/dev/null || true
                ;;
            error)
                espeak "Error" 2>/dev/null || true
                ;;
            retry)
                espeak "Retrying" 2>/dev/null || true
                ;;
        esac
    fi
}

# Play success sound
play_success_sound() {
    if [[ -n "$SOUND_SUCCESS" ]]; then
        play_sound "success" "$SOUND_SUCCESS"
    else
        # Use system sound
        if command -v afplay >/dev/null 2>&1; then
            afplay /System/Library/Sounds/"$DEFAULT_SUCCESS_SOUND".aiff 2>/dev/null || true
        fi
    fi
}

# Play error sound
play_error_sound() {
    if [[ -n "$SOUND_ERROR" ]]; then
        play_sound "error" "$SOUND_ERROR"
    else
        # Use system sound
        if command -v afplay >/dev/null 2>&1; then
            afplay /System/Library/Sounds/"$DEFAULT_ERROR_SOUND".aiff 2>/dev/null || true
        fi
    fi
}

# Play retry sound
play_retry_sound() {
    if [[ -n "$SOUND_RETRY" ]]; then
        play_sound "retry" "$SOUND_RETRY"
    else
        # Use system sound
        if command -v afplay >/dev/null 2>&1; then
            afplay /System/Library/Sounds/"$DEFAULT_RETRY_SOUND".aiff 2>/dev/null || true
        fi
    fi
}

# Plugin initialization
plugin_init() {
    echo "Sound plugin initialized"
}

# Plugin cleanup
plugin_cleanup() {
    echo "Sound plugin cleaned up"
}

# Export functions
export -f play_success_sound play_error_sound play_retry_sound
