# Examples

This document provides practical examples of using `please` in various scenarios.

## Basic Usage

### File Operations

```bash
# Create directory in /etc
mkdir /etc/myapp
# -> permission denied → please → sudo mkdir /etc/myapp  🙏

# Create directory in /usr/local
mkdir /usr/local/bin/myapp
# -> permission denied → please → sudo mkdir /usr/local/bin/myapp  🙏

# Create directory in /var
mkdir /var/log/myapp
# -> permission denied → please → sudo mkdir /var/log/myapp  🙏
```

### File Permissions

```bash
# Make script executable
chmod +x /usr/local/bin/script
# -> permission denied → please → sudo chmod +x /usr/local/bin/script  🙏

# Change ownership
chown root:root /etc/config
# -> permission denied → please → sudo chown root:root /etc/config  🙏

# Change permissions
chmod 644 /etc/config
# -> permission denied → please → sudo chmod 644 /etc/config  🙏
```

### System Operations

```bash
# Mount filesystem
mount /dev/sdb1 /mnt
# -> permission denied → please → sudo mount /dev/sdb1 /mnt  🙏

# Unmount filesystem
umount /mnt
# -> permission denied → please → sudo umount /mnt  🙏

# Start service
systemctl start nginx
# -> permission denied → please → sudo systemctl start nginx  🙏

# Stop service
systemctl stop nginx
# -> permission denied → please → sudo systemctl stop nginx  🙏
```

## Configuration Examples

### Basic Configuration

```bash
# Add to ~/.bashrc
export PLEASE_COOLDOWN=1
export PLEASE_TEACH=0
export PLEASE_LOG=""
```

### Advanced Configuration

```bash
# Add to ~/.bashrc
export PLEASE_COOLDOWN=2          # 2-second cooldown
export PLEASE_TEACH=1              # Enable teach mode
export PLEASE_LOG=~/.please.log   # Enable logging
```

### Teach Mode Example

```bash
# Enable teach mode
export PLEASE_TEACH=1

# Try a command that needs sudo
mkdir /etc/test
# -> permission denied → please → sudo mkdir /etc/test  🙏
# 
# 💡 Sudo tips:
#   sudo -k                    # Clear cached credentials
#   sudo -S                    # Read password from stdin
#   sudo -v                    # Validate credentials
#   sudo -n                    # Non-interactive mode
```

### Logging Example

```bash
# Enable logging
export PLEASE_LOG=~/.please.log

# Try commands that need sudo
mkdir /etc/test1
mkdir /etc/test2

# Check the log
cat ~/.please.log
# 2024-01-01 12:00:00: Retrying: mkdir /etc/test1
# 2024-01-01 12:00:01: Retrying: mkdir /etc/test2
```

## Shell Integration

### Bash Integration

```bash
# Add to ~/.bashrc
source ~/.local/bin/please
```

### Zsh Integration

```bash
# Add to ~/.zshrc
source ~/.local/bin/please
```

### Fish Integration

```fish
# Add to ~/.config/fish/config.fish
source ~/.local/bin/please
```

## Real-World Scenarios

### Development Setup

```bash
# Install development tools
mkdir /usr/local/bin
# -> permission denied → please → sudo mkdir /usr/local/bin  🙏

# Install a script
cp my-script.sh /usr/local/bin/
# -> permission denied → please → sudo cp my-script.sh /usr/local/bin/  🙏

# Make it executable
chmod +x /usr/local/bin/my-script.sh
# -> permission denied → please → sudo chmod +x /usr/local/bin/my-script.sh  🙏
```

### System Administration

```bash
# Create system user
useradd -r -s /bin/false myapp
# -> permission denied → please → sudo useradd -r -s /bin/false myapp  🙏

# Create system directory
mkdir /var/lib/myapp
# -> permission denied → please → sudo mkdir /var/lib/myapp  🙏

# Set ownership
chown myapp:myapp /var/lib/myapp
# -> permission denied → please → sudo chown myapp:myapp /var/lib/myapp  🙏
```

### Configuration Management

```bash
# Create configuration directory
mkdir /etc/myapp
# -> permission denied → please → sudo mkdir /etc/myapp  🙏

# Copy configuration
cp config.conf /etc/myapp/
# -> permission denied → please → sudo cp config.conf /etc/myapp/  🙏

# Set permissions
chmod 644 /etc/myapp/config.conf
# -> permission denied → please → sudo chmod 644 /etc/myapp/config.conf  🙏
```

### Service Management

```bash
# Start a service
systemctl start myapp
# -> permission denied → please → sudo systemctl start myapp  🙏

# Enable a service
systemctl enable myapp
# -> permission denied → please → sudo systemctl enable myapp  🙏

# Restart a service
systemctl restart myapp
# -> permission denied → please → sudo systemctl restart myapp  🙏
```

## Advanced Examples

### Custom Cooldown

```bash
# Set longer cooldown for safety
export PLEASE_COOLDOWN=5

# Try a command
mkdir /etc/test
# -> permission denied → please → sudo mkdir /etc/test  🙏
# (5-second cooldown)
```

### Conditional Usage

```bash
# Only retry if exit code is 126
if [[ $? -eq 126 ]]; then
    please $?
fi
```

### Manual Retry

```bash
# Manual retry without automatic detection
please 126
```

### Testing Permission Detection

```bash
# Test different exit codes
__please_is_perm_error 0 "ls -la"      # -> no
__please_is_perm_error 1 "ls -la"      # -> no
__please_is_perm_error 126 "mkdir /etc" # -> yes
__please_is_perm_error 13 "chmod +x"   # -> yes
```

## Troubleshooting Examples

### Debug Mode

```bash
# Enable debug mode
set -x

# Try a command
mkdir /etc/test
# (shows detailed execution)

# Disable debug mode
set +x
```

### Check Function Availability

```bash
# Check if please function exists
type please
# -> please is a function

# Check if trap is set
trap -p DEBUG
# -> trap -- '__please_trap "${BASH_COMMAND}" "$?"' DEBUG
```

### Test Installation

```bash
# Test basic functionality
please --version
# -> please v1.0.0

please --help
# -> (shows help)

# Test permission detection
__please_is_perm_error 126 "test"
# -> yes
```

## Integration Examples

### With Other Tools

```bash
# Use with git
git config --global user.name "John Doe"
# -> permission denied → please → sudo git config --global user.name "John Doe"  🙏

# Use with npm
npm install -g package
# -> permission denied → please → sudo npm install -g package  🙏

# Use with pip
pip install package
# -> permission denied → please → sudo pip install package  🙏
```

### In Scripts

```bash
#!/bin/bash
# Example script using please

# Create directory
mkdir /var/log/myapp
# (please will handle permission errors automatically)

# Set permissions
chmod 755 /var/log/myapp
# (please will handle permission errors automatically)
```

### With Docker

```bash
# Run container with privileged access
docker run --privileged -it ubuntu bash
# -> permission denied → please → sudo docker run --privileged -it ubuntu bash  🙏
```

## Best Practices

### 1. Use Appropriate Cooldown

```bash
# For safety-critical operations
export PLEASE_COOLDOWN=3

# For development
export PLEASE_COOLDOWN=1
```

### 2. Enable Logging for Auditing

```bash
# For production systems
export PLEASE_LOG=/var/log/please.log
```

### 3. Use Teach Mode for Learning

```bash
# For new users
export PLEASE_TEACH=1
```

### 4. Test Your Configuration

```bash
# Test the setup
mkdir /etc/test-please
# Should trigger please after permission denied
```

## Common Patterns

### Development Workflow

```bash
# 1. Create project directory
mkdir /usr/local/src/myproject
# -> permission denied → please → sudo mkdir /usr/local/src/myproject  🙏

# 2. Set ownership
chown $USER:$USER /usr/local/src/myproject
# -> permission denied → please → sudo chown $USER:$USER /usr/local/src/myproject  🙏

# 3. Set permissions
chmod 755 /usr/local/src/myproject
# -> permission denied → please → sudo chmod 755 /usr/local/src/myproject  🙏
```

### System Maintenance

```bash
# 1. Create log directory
mkdir /var/log/myapp
# -> permission denied → please → sudo mkdir /var/log/myapp  🙏

# 2. Set permissions
chmod 755 /var/log/myapp
# -> permission denied → please → sudo chmod 755 /var/log/myapp  🙏

# 3. Set ownership
chown myapp:myapp /var/log/myapp
# -> permission denied → please → sudo chown myapp:myapp /var/log/myapp  🙏
```

### Configuration Management

```bash
# 1. Create config directory
mkdir /etc/myapp
# -> permission denied → please → sudo mkdir /etc/myapp  🙏

# 2. Copy configuration
cp config.conf /etc/myapp/
# -> permission denied → please → sudo cp config.conf /etc/myapp/  🙏

# 3. Set permissions
chmod 644 /etc/myapp/config.conf
# -> permission denied → please → sudo chmod 644 /etc/myapp/config.conf  🙏
```

These examples demonstrate the practical usage of `please` in various scenarios, showing how it can streamline common system administration tasks while maintaining security and usability.
