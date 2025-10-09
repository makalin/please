# Installation Guide

This guide covers various ways to install `please` on different systems.

## Quick Install

### One-liner (recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/makalin/please/main/install.sh | bash
```

### Manual installation

```bash
# Download the script
curl -fsSL https://raw.githubusercontent.com/makalin/please/main/please.sh -o ~/.local/bin/please

# Make it executable
chmod +x ~/.local/bin/please

# Add to your shell
echo 'source ~/.local/bin/please' >> ~/.bashrc
```

## Installation Methods

### 1. User Installation (Recommended)

Install `please` in your user directory:

```bash
# Clone the repository
git clone https://github.com/makalin/please.git
cd please

# Run the installer
./install.sh

# Or specify custom directory
./install.sh --dir ~/.local/bin
```

### 2. System-wide Installation

Install `please` system-wide (requires root):

```bash
# Clone the repository
git clone https://github.com/makalin/please.git
cd please

# Install system-wide
sudo ./install.sh --system
```

### 3. Package Manager Installation

#### Homebrew (macOS)

```bash
# Add the tap (when available)
brew tap makalin/please

# Install please
brew install please
```

#### AUR (Arch Linux)

```bash
# Install from AUR (when available)
yay -S please
# or
paru -S please
```

#### Manual Package Installation

```bash
# Download the latest release
wget https://github.com/makalin/please/releases/latest/download/please.tar.gz

# Extract and install
tar -xzf please.tar.gz
cd please
sudo ./install.sh --system
```

## Shell Integration

### Bash

Add to your `~/.bashrc`:

```bash
# please — Polite Sudo Wrapper
source ~/.local/bin/please
```

### Zsh

Add to your `~/.zshrc`:

```bash
# please — Polite Sudo Wrapper
source ~/.local/bin/please
```

### Fish

Add to your `~/.config/fish/config.fish`:

```fish
# please — Polite Sudo Wrapper
source ~/.local/bin/please
```

## Configuration

### Environment Variables

Set these in your shell configuration:

```bash
# Cooldown time in seconds (default: 1)
export PLEASE_COOLDOWN=1

# Enable teach mode (shows sudo tips)
export PLEASE_TEACH=1

# Enable logging
export PLEASE_LOG=~/.please.log
```

### Teach Mode

Enable teach mode to get helpful `sudo` tips:

```bash
export PLEASE_TEACH=1
```

This will show `tldr sudo` tips after a retry (requires `tldr` to be installed).

### Logging

Enable logging to track retry attempts:

```bash
export PLEASE_LOG=~/.please.log
```

## Verification

After installation, verify that `please` is working:

```bash
# Check version
please --version

# Check help
please --help

# Test with a permission error
mkdir /etc/test-please
# Should trigger please after permission denied
```

## Troubleshooting

### Command not found

If `please` command is not found:

1. Check if the script is in your PATH:
   ```bash
   echo $PATH
   ls -la ~/.local/bin/please
   ```

2. Reload your shell configuration:
   ```bash
   source ~/.bashrc
   # or
   source ~/.zshrc
   ```

3. Check if the script is executable:
   ```bash
   ls -la ~/.local/bin/please
   chmod +x ~/.local/bin/please
   ```

### Shell compatibility

If you're using a shell other than bash:

1. **Zsh**: Should work with `emulate bash` or by sourcing via bash
2. **Fish**: Use a wrapper script that launches bash
3. **Dash**: Limited support, use bash instead

### Permission issues

If you get permission errors during installation:

1. Check file permissions:
   ```bash
   ls -la ~/.local/bin/please
   ```

2. Fix permissions:
   ```bash
   chmod +x ~/.local/bin/please
   ```

3. Check directory permissions:
   ```bash
   ls -la ~/.local/bin/
   ```

## Uninstallation

### User Installation

```bash
# Run the uninstaller
./uninstall.sh

# Or specify the installation directory
./uninstall.sh --dir ~/.local/bin
```

### System-wide Installation

```bash
# Run the uninstaller with sudo
sudo ./uninstall.sh --system
```

### Manual Uninstallation

```bash
# Remove the script
rm -f ~/.local/bin/please

# Remove from shell configuration
sed -i.bak '/source.*please/d' ~/.bashrc
```

## Development Installation

For development and testing:

```bash
# Clone the repository
git clone https://github.com/makalin/please.git
cd please

# Make scripts executable
chmod +x *.sh tests/*.sh

# Run tests
make test

# Install locally
make install
```

## Requirements

- Bash 4+ (works in Zsh/Fish when sourced via bash)
- `sudo` installed
- (Optional) `tldr` for teach-mode tips
- (Optional) `bc` for advanced features

## Supported Systems

- Linux (Ubuntu, Debian, CentOS, RHEL, Arch, etc.)
- macOS (10.14+)
- Windows (via WSL, Git Bash, or MSYS2)
- FreeBSD
- OpenBSD

## Security Considerations

- `please` only retries commands that failed with permission errors
- It does not execute arbitrary commands
- The 1-second cooldown allows you to cancel with Ctrl+C
- No telemetry or data collection
- No network connections (except for installation)

## Support

If you encounter issues:

1. Check the [troubleshooting section](#troubleshooting)
2. Run the test suite: `make test`
3. Check the [GitHub issues](https://github.com/makalin/please/issues)
4. Create a new issue with details about your system and the error
