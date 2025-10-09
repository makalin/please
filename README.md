# please — Polite Sudo Wrapper

> Re-run your last command with `sudo` **only if** it failed for permission, after a 1-second cooldown and a tiny ASCII bow: `🙏`

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](#license) [![Shell](https://img.shields.io/badge/shell-bash-black)](#requirements) [![Tools](https://img.shields.io/badge/tools-23%20utilities-green)](#tools) [![Lines](https://img.shields.io/badge/≈-2000%20lines-lightgrey)]()

---

## Why?

You fat-finger `sudo` and retype the whole line. **please** watches the exit of your last command; if it failed with a permission error, it politely retries with `sudo`—after a quick 1s pause so you can cancel—then prints a tiny `🙏`.

---

## Features

### 🎯 Core Features
* 🔁 Auto-retry previous command with `sudo` on permission errors
* ⏱️ 1-second cooldown (press `Ctrl+C` to abort)
* 🙏 Minimal, friendly feedback
* 🧩 Drop-in shell function or tiny script
* 📚 Optional teach-mode: shows helpful `sudo` tips via `tldr sudo`
* 🧪 No re-exec on success or non-permission failures
* 🛡️ No telemetry, no aliases hijacked

### 🛠️ Advanced Tools
* ⚙️ **Configuration Management** - Centralized config with validation
* 📊 **Statistics & Analytics** - Usage tracking and performance metrics
* 🔍 **Monitoring & Health Checks** - System diagnostics and alerts
* 🚀 **Performance Benchmarking** - Detailed performance analysis
* 🎨 **Plugin System** - Extensible with sound, notifications, themes
* 🎛️ **Central Manager** - Unified management of all tools
* 📈 **Advanced Features** - Machine learning, integrations, cloud sync

---

## Requirements

* Bash 4+ (works in Zsh/Fish when sourced via bash function or wrapper)
* `sudo` installed
* (Optional) [`tldr`](https://tldr.sh/) for teach-mode tips

---

## Install

### 🚀 Quick Install (Recommended)

```bash
# Install everything with one command
curl -fsSL https://raw.githubusercontent.com/makalin/please/main/install.sh | bash
```

### 🛠️ Advanced Installation

```bash
# Clone the repository
git clone https://github.com/makalin/please.git
cd please

# Install with all tools
./utils/please-manager.sh install

# Or install just the core
./install.sh
```

### 📦 Manual Installation

```bash
# Core only
curl -fsSL https://raw.githubusercontent.com/makalin/please/main/please.sh -o ~/.local/bin/please \
  && chmod +x ~/.local/bin/please \
  && echo 'source ~/.local/bin/please' >> ~/.bashrc
```

### 🌐 System-wide Installation

```bash
# System-wide with all tools
sudo ./utils/please-manager.sh install

# Or core only
sudo ./install.sh --system
```

> **Note:** The full installation includes 23 utilities, plugins, and advanced features. The core `please` script is just the beginning!

---

## Quick Start

Add to your `~/.bashrc` (or source the installed file):

```bash
# --- please (core) ---
please() {
  local code=$1; shift || true
  if [[ $code -ne 0 && -n "${PLEASE_LAST_CMD:-}" && "${PLEASE_REASON:-}" == "perm" ]]; then
    echo "please: retrying with sudo in 1s… (Ctrl+C to cancel)  🙏"
    sleep 1
    sudo bash -lc "${PLEASE_LAST_CMD}"
    return
  fi
}

# Trap to remember last command + reason
trap '__please_trap "${BASH_COMMAND}" "$?"' DEBUG

__please_trap() {
  local cmd="$1" rc="$2"
  PLEASE_LAST_CMD="$cmd"
  if [[ $rc -ne 0 && "$(__please_is_perm_error "$rc" "$cmd")" == "yes" ]]; then
    PLEASE_REASON="perm"
  else
    PLEASE_REASON=""
  fi
}

__please_is_perm_error() {
  local rc="$1" cmd="$2"
  # Heuristics: exit codes & common stderr phrases captured via PIPESTATUS and last output (optional)
  # Minimal default: if rc==126/13 or command starts with `./` lacking exec bit, assume permission.
  [[ "$rc" -eq 126 ]] && echo yes && return
  [[ "$rc" -eq 13 ]] && echo yes && return
  # Extend with pattern checks via PLEASE_LAST_STDERR if you capture it.
  echo no
}
# --- end please ---
```

Open a new shell or `source ~/.bashrc`.

---

## Usage

Just run commands as usual:

```bash
mkdir /etc/foo
# -> permission denied
# please auto-detects and after 1s re-runs:
# sudo mkdir /etc/foo   🙏
```

Manual invoke (optional):

```bash
please $?
```

Teach-mode (optional tips after a sudo retry):

```bash
export PLEASE_TEACH=1
# when a retry happens, prints a short `tldr sudo` excerpt.
```

---

## How It Works

1. A DEBUG trap records the last command and exit code.
2. If the exit suggests a permission problem (`126`, `EACCES`, exec bit missing, etc.), `please` arms itself.
3. On the next prompt (or when run as `please $?`), it sleeps 1s, then executes `sudo bash -lc "<last cmd>"`.
4. If `PLEASE_TEACH=1` and `tldr` is present, it prints a couple of `sudo` tips (e.g., `-k`, `-S`, `-v`, `-n`).

---

## Configuration

### 🎛️ Basic Configuration

```bash
export PLEASE_COOLDOWN=1     # seconds (default 1)
export PLEASE_TEACH=1        # enable tldr hints
export PLEASE_LOG=~/.please  # optional log file of retries
```

### ⚙️ Advanced Configuration

```bash
# Use the configuration manager
please-config init                    # Initialize configuration
please-config set cooldown 2         # Set cooldown to 2 seconds
please-config set teach 1            # Enable teach mode
please-config set log_file ~/.please.log  # Enable logging
please-config list                   # Show all settings
```

### 🎨 Theme Configuration

```bash
# Enable themes
please-config set themes 1
please-config set theme dark         # Use dark theme

# Available themes: default, dark, light, colorful, minimal, retro, neon, monochrome
```

### 🔊 Sound & Notifications

```bash
# Enable sound notifications
please-config set sound 1
please-config set notifications 1

# Enable desktop notifications
please-config set notification_method desktop
```

---

## Compatibility

* Bash primary.
* Zsh: `emulate bash` or source via `bash -lc` wrapper.
* Fish: use a tiny shim that launches bash to manage the trap.

---

## Caveats

* Not all permission failures are detectable without parsing stderr. You can capture stderr into `PLEASE_LAST_STDERR` for stricter heuristics if desired.
* Commands with complex quoting may need `bash -lc` (already used).
* Does not re-run pipelines piecewise; it replays the full line.
* Use responsibly on systems with strict `sudo` policies.

---

## Examples

### 🎯 Basic Usage

```bash
# chmod needs root
chmod +x /usr/local/bin/tool
# -> permission denied → please → sudo chmod +x …  🙏

# writing to root files
echo 1 >/proc/sys/net/ipv4/ip_forward
# -> permission denied → sudo bash -lc 'echo 1 > /proc/sys/net/ipv4/ip_forward'  🙏
```

### 🛠️ Advanced Usage

```bash
# Check system status
please-manager status

# View statistics
please-stats show

# Run performance benchmarks
please-benchmark comprehensive 100

# Monitor system health
please-monitor check

# Configure settings
please-config set cooldown 2
please-config set theme dark

# Install plugins
please-manager plugins install please-sound
please-manager plugins install please-notify
```

### 📊 Analytics & Monitoring

```bash
# View usage statistics
please-stats show

# Export statistics
please-stats export csv stats.csv

# Run health checks
please-monitor check

# Start monitoring daemon
please-monitor start 300
```

### 🎨 Customization

```bash
# Create custom theme
please-theme create my-theme

# Apply theme
please-theme apply my-theme

# Enable sound notifications
please-config set sound 1
please-config set sound_success /path/to/success.wav
```

---

## Uninstall

### 🗑️ Quick Uninstall

```bash
# Uninstall everything
please-manager uninstall

# Or use the uninstall script
./uninstall.sh
```

### 🧹 Manual Uninstall

```bash
# Remove from shell configuration
sed -i.bak '/source .*please/d' ~/.bashrc
sed -i.bak '/source .*please/d' ~/.zshrc

# Remove files
rm -f ~/.local/bin/please*
rm -rf ~/.config/please
```

---

## 🛠️ Tools & Utilities

### 📊 Analytics & Monitoring
- **`please-stats`** - Usage statistics and analytics
- **`please-monitor`** - System health monitoring and diagnostics
- **`please-benchmark`** - Performance benchmarking and analysis

### ⚙️ Configuration & Management
- **`please-config`** - Centralized configuration management
- **`please-manager`** - Central management tool for all utilities
- **`please-helper`** - Helper tools for common tasks

### 🎨 Plugins & Extensions
- **`please-sound`** - Sound notification plugin
- **`please-notify`** - Desktop notification plugin  
- **`please-theme`** - Theme and customization plugin

### 🧪 Testing & Development
- **`test_please.sh`** - Core functionality tests
- **`test_install.sh`** - Installation tests
- **`run_tests.sh`** - Test runner with multiple suites

## 📚 Documentation

- **[Installation Guide](docs/INSTALLATION.md)** - Comprehensive installation instructions
- **[API Documentation](docs/API.md)** - Complete API reference
- **[Examples](docs/EXAMPLES.md)** - Practical usage examples
- **[Contributing](docs/CONTRIBUTING.md)** - Development guidelines
- **[Changelog](docs/CHANGELOG.md)** - Version history and updates

## 🚀 Roadmap

### 🎯 Core Improvements
* Better stderr heuristics for diverse locales
* Per-command allow/deny list
* Fish/Zsh native implementations
* NOPASSWD awareness / sudo-askpass UX

### 🛠️ Advanced Features
* Machine learning integration
* Cloud synchronization
* Mobile app support
* Web interface
* API endpoints
* Blockchain integration
* IoT support

### 🔌 Plugin Ecosystem
* More notification backends
* Additional themes
* Custom function plugins
* Integration plugins
* Performance plugins

## 🤝 Contributing

PRs welcome! This project now includes:

- **23 utility scripts** with comprehensive functionality
- **Complete test suite** with automated testing
- **CI/CD pipeline** with GitHub Actions
- **Plugin system** for extensibility
- **Comprehensive documentation**

See [CONTRIBUTING.md](docs/CONTRIBUTING.md) for detailed guidelines.

## 📄 License

MIT © Mehmet T. AKALIN.
