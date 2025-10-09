# API Documentation

This document describes the API and configuration options for `please`.

## Core Functions

### `please([exit_code])`

The main function that handles retry logic.

**Parameters:**
- `exit_code` (optional): Exit code from the previous command. Defaults to `$?`.

**Returns:**
- Exit code from the retry attempt or original exit code.

**Example:**
```bash
# Automatic usage (via trap)
mkdir /etc/foo
# -> permission denied → please → sudo mkdir /etc/foo  🙏

# Manual usage
please $?
```

### `__please_trap(command, exit_code)`

Internal function that captures command information and determines if it was a permission error.

**Parameters:**
- `command`: The command that was executed
- `exit_code`: The exit code from the command

**Returns:**
- None (sets global variables)

**Global Variables Set:**
- `PLEASE_LAST_CMD`: The last executed command
- `PLEASE_REASON`: Set to "perm" if permission error detected

### `__please_is_perm_error(exit_code, command)`

Determines if an exit code and command combination indicates a permission error.

**Parameters:**
- `exit_code`: The exit code to check
- `command`: The command that was executed

**Returns:**
- "yes" if permission error detected
- "no" if not a permission error

**Detection Logic:**
1. Exit code 126 (Permission denied or command is not an executable)
2. Exit code 13 (Permission denied - EACCES)
3. Command pattern matching:
   - Commands with `/etc/` paths
   - Commands with `/usr/local/` paths
   - Commands with `/var/` paths
   - `chmod`, `chown`, `mount`, `umount` commands
   - `systemctl`, `service` commands
4. Stderr pattern matching (when `PLEASE_LAST_STDERR` is set):
   - "Permission denied"
   - "permission denied"
   - "Operation not permitted"
   - "operation not permitted"
   - "Access denied"
   - "access denied"

## Configuration Variables

### `PLEASE_COOLDOWN`

**Type:** Integer  
**Default:** 1  
**Description:** Cooldown time in seconds before retrying with sudo.

**Example:**
```bash
export PLEASE_COOLDOWN=2  # 2-second cooldown
```

### `PLEASE_TEACH`

**Type:** Integer (0 or 1)  
**Default:** 0  
**Description:** Enable teach mode to show sudo tips after retry.

**Example:**
```bash
export PLEASE_TEACH=1  # Enable teach mode
```

**Requirements:**
- `tldr` command must be available
- Only works when `tldr sudo` command succeeds

### `PLEASE_LOG`

**Type:** String (file path)  
**Default:** (empty, logging disabled)  
**Description:** Path to log file for retry attempts.

**Example:**
```bash
export PLEASE_LOG=~/.please.log  # Enable logging
```

**Log Format:**
```
2024-01-01 12:00:00: Retrying: mkdir /etc/foo
```

### `PLEASE_LAST_CMD`

**Type:** String  
**Default:** (empty)  
**Description:** Internal variable storing the last executed command.

**Note:** This is set automatically by the trap function.

### `PLEASE_REASON`

**Type:** String  
**Default:** (empty)  
**Description:** Internal variable storing the reason for retry.

**Values:**
- "perm": Permission error detected
- "": No retry needed

**Note:** This is set automatically by the trap function.

### `PLEASE_LAST_STDERR`

**Type:** String  
**Default:** (empty)  
**Description:** Internal variable for storing stderr from the last command.

**Note:** This is not currently implemented but reserved for future use.

## Command Line Interface

### `please --help`

Display help information.

**Output:**
```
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
```

### `please --version`

Display version information.

**Output:**
```
please v1.0.0
```

### `please [exit_code]`

Retry the last command with sudo if it was a permission error.

**Parameters:**
- `exit_code`: Exit code from the previous command

**Example:**
```bash
mkdir /etc/foo
please $?  # Retry with sudo if permission error
```

## Shell Integration

### DEBUG Trap

The script sets up a DEBUG trap to automatically capture command information:

```bash
trap '__please_trap "${BASH_COMMAND}" "$?"' DEBUG
```

This trap:
1. Captures every command before execution
2. Records the command and exit code
3. Determines if it was a permission error
4. Sets up the retry mechanism

### Function Export

Functions are exported for cross-shell compatibility:

```bash
export -f please __please_trap __please_is_perm_error __please_enhanced_trap
```

## Error Handling

### Exit Codes

- **0**: Success
- **1**: General error (not retried)
- **13**: Permission denied (EACCES) - retried
- **126**: Permission denied or command not executable - retried
- **Other**: Not retried

### Error Messages

- **Retry message**: "please: retrying with sudo in 1s… (Ctrl+C to cancel) 🙏"
- **Teach mode**: Shows `tldr sudo` tips after retry
- **Logging**: Writes to log file if `PLEASE_LOG` is set

### Cancellation

Users can cancel the retry by pressing `Ctrl+C` during the cooldown period.

## Examples

### Basic Usage

```bash
# Automatic retry
mkdir /etc/foo
# -> permission denied → please → sudo mkdir /etc/foo  🙏

# Manual retry
mkdir /etc/foo
please $?
```

### Configuration

```bash
# Set cooldown to 2 seconds
export PLEASE_COOLDOWN=2

# Enable teach mode
export PLEASE_TEACH=1

# Enable logging
export PLEASE_LOG=~/.please.log
```

### Advanced Usage

```bash
# Test permission detection
__please_is_perm_error 126 "mkdir /etc/test"
# -> yes

__please_is_perm_error 0 "ls -la"
# -> no
```

## Troubleshooting

### Common Issues

1. **Function not found**
   - Ensure the script is sourced: `source ~/.local/bin/please`
   - Check if functions are exported: `declare -f please`

2. **Trap not working**
   - Verify DEBUG trap is set: `trap -p DEBUG`
   - Check shell compatibility

3. **Permission detection not working**
   - Check exit codes: `echo $?`
   - Verify command patterns match
   - Test with `__please_is_perm_error`

### Debug Mode

Enable debug mode for troubleshooting:

```bash
set -x  # Enable debug mode
# Run your commands
set +x  # Disable debug mode
```

## Security Considerations

- Only retries commands that failed with permission errors
- 1-second cooldown allows cancellation
- No arbitrary command execution
- No network connections
- No telemetry or data collection
- Logs only retry attempts (if enabled)

## Performance

- Minimal overhead (trap function only)
- No background processes
- No persistent state
- Fast permission detection
- Efficient command matching
