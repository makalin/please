# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- Initial project structure
- Core please functionality
- Installation and uninstallation scripts
- Comprehensive test suite
- CI/CD pipeline
- Documentation

### Changed
- Nothing yet

### Deprecated
- Nothing yet

### Removed
- Nothing yet

### Fixed
- Nothing yet

### Security
- Nothing yet

## [1.0.0] - 2024-01-01

### Added
- **Core Functionality**
  - Auto-retry previous command with `sudo` on permission errors
  - 1-second cooldown (configurable via `PLEASE_COOLDOWN`)
  - Minimal, friendly feedback with 🙏
  - Optional teach-mode tips (set `PLEASE_TEACH=1`)
  - Optional logging (set `PLEASE_LOG=/path/to/log`)

- **Installation System**
  - User installation (`./install.sh`)
  - System-wide installation (`./install.sh --system`)
  - Uninstallation script (`./uninstall.sh`)
  - Automatic shell integration
  - Support for multiple shells (Bash, Zsh, Fish)

- **Configuration Options**
  - `PLEASE_COOLDOWN`: Cooldown time in seconds (default: 1)
  - `PLEASE_TEACH`: Enable teach mode (default: 0)
  - `PLEASE_LOG`: Log file path (default: disabled)

- **Permission Detection**
  - Exit code detection (126, 13)
  - Command pattern detection (`/etc/`, `/usr/local/`, `chmod`, etc.)
  - Stderr pattern detection (when available)
  - Heuristic-based detection

- **Shell Integration**
  - DEBUG trap for command capture
  - Function export for cross-shell compatibility
  - Automatic shell detection
  - RC file management

- **Testing Suite**
  - Core functionality tests
  - Installation tests
  - Test runner with multiple test suites
  - Comprehensive test coverage

- **Build System**
  - Makefile with multiple targets
  - Build automation
  - Distribution creation
  - Development tools

- **CI/CD Pipeline**
  - GitHub Actions workflow
  - Multi-shell testing
  - Linting with ShellCheck
  - Security scanning
  - Performance testing
  - Documentation validation

- **Documentation**
  - Comprehensive README
  - Installation guide
  - Contributing guidelines
  - API documentation
  - Examples and tutorials

### Technical Details

- **Shell Compatibility**: Bash 4+, Zsh, Fish
- **Dependencies**: `sudo`, `bash`, `bc` (optional)
- **Size**: ~50 lines of core code
- **Performance**: Minimal overhead
- **Security**: No network connections, no telemetry

### Examples

```bash
# Basic usage
mkdir /etc/foo
# -> permission denied → please → sudo mkdir /etc/foo  🙏

# Configuration
export PLEASE_COOLDOWN=2
export PLEASE_TEACH=1
export PLEASE_LOG=~/.please.log

# Installation
curl -fsSL https://raw.githubusercontent.com/makalin/please/main/install.sh | bash
```

## [0.9.0] - 2023-12-15

### Added
- Initial prototype
- Basic permission detection
- Simple retry mechanism

### Changed
- Nothing yet

### Deprecated
- Nothing yet

### Removed
- Nothing yet

### Fixed
- Nothing yet

### Security
- Nothing yet

---

## Release Notes

### Version 1.0.0

This is the first stable release of `please`. It includes all core functionality, comprehensive testing, and production-ready features.

**Key Features:**
- Auto-retry with sudo on permission errors
- Configurable cooldown and logging
- Multi-shell support
- Easy installation and uninstallation
- Comprehensive test suite
- CI/CD pipeline

**Installation:**
```bash
curl -fsSL https://raw.githubusercontent.com/makalin/please/main/install.sh | bash
```

**Breaking Changes:**
- None (first release)

**Migration Guide:**
- N/A (first release)

### Version 0.9.0

This was the initial prototype version with basic functionality.

**Key Features:**
- Basic permission detection
- Simple retry mechanism
- Minimal configuration

**Breaking Changes:**
- N/A (prototype)

---

## How to Read This Changelog

- **[Added]** for new features
- **[Changed]** for changes in existing functionality
- **[Deprecated]** for soon-to-be removed features
- **[Removed]** for now removed features
- **[Fixed]** for any bug fixes
- **[Security]** for security improvements

## Links

- [GitHub Repository](https://github.com/makalin/please)
- [Issue Tracker](https://github.com/makalin/please/issues)
- [Releases](https://github.com/makalin/please/releases)
- [Documentation](https://github.com/makalin/please#readme)
