# please — Makefile
# MIT © Mehmet T. AKALIN

# Configuration
PACKAGE_NAME = please
VERSION = 1.0.0
AUTHOR = "Mehmet T. AKALIN"
LICENSE = MIT

# Directories
SRC_DIR = .
TEST_DIR = tests
DIST_DIR = dist
DOCS_DIR = docs

# Files
MAIN_SCRIPT = please.sh
INSTALL_SCRIPT = install.sh
UNINSTALL_SCRIPT = uninstall.sh
README = README.md
LICENSE_FILE = LICENSE

# Test files
TEST_CORE = $(TEST_DIR)/test_please.sh
TEST_INSTALL = $(TEST_DIR)/test_install.sh
TEST_RUNNER = $(TEST_DIR)/run_tests.sh

# Installation paths
PREFIX ?= /usr/local
BINDIR = $(PREFIX)/bin
MANDIR = $(PREFIX)/share/man/man1
DOCDIR = $(PREFIX)/share/doc/$(PACKAGE_NAME)

# Colors for output
RED = \033[0;31m
GREEN = \033[0;32m
YELLOW = \033[1;33m
BLUE = \033[0;34m
NC = \033[0m # No Color

# Default target
.PHONY: all
all: help

# Help target
.PHONY: help
help: ## Show this help message
	@echo "$(BLUE)please — Makefile$(NC)"
	@echo ""
	@echo "$(GREEN)Available targets:$(NC)"
	@awk 'BEGIN {FS = ":.*?## "} /^[a-zA-Z_-]+:.*?## / {printf "  $(YELLOW)%-15s$(NC) %s\n", $$1, $$2}' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(GREEN)Configuration:$(NC)"
	@echo "  PREFIX=$(PREFIX)"
	@echo "  VERSION=$(VERSION)"
	@echo "  AUTHOR=$(AUTHOR)"
	@echo ""

# Check dependencies
.PHONY: check-deps
check-deps: ## Check build dependencies
	@echo "$(BLUE)Checking dependencies...$(NC)"
	@command -v bash >/dev/null 2>&1 || (echo "$(RED)Error: bash is required$(NC)" && exit 1)
	@command -v chmod >/dev/null 2>&1 || (echo "$(RED)Error: chmod is required$(NC)" && exit 1)
	@echo "$(GREEN)✓ All dependencies available$(NC)"

# Make scripts executable
.PHONY: chmod
chmod: ## Make scripts executable
	@echo "$(BLUE)Making scripts executable...$(NC)"
	@chmod +x $(MAIN_SCRIPT) $(INSTALL_SCRIPT) $(UNINSTALL_SCRIPT)
	@chmod +x $(TEST_CORE) $(TEST_INSTALL) $(TEST_RUNNER)
	@echo "$(GREEN)✓ Scripts made executable$(NC)"

# Lint scripts
.PHONY: lint
lint: ## Lint shell scripts
	@echo "$(BLUE)Linting shell scripts...$(NC)"
	@if command -v shellcheck >/dev/null 2>&1; then \
		shellcheck $(MAIN_SCRIPT) $(INSTALL_SCRIPT) $(UNINSTALL_SCRIPT) $(TEST_CORE) $(TEST_INSTALL) $(TEST_RUNNER); \
		echo "$(GREEN)✓ Shell scripts linted$(NC)"; \
	else \
		echo "$(YELLOW)⚠ shellcheck not found, skipping linting$(NC)"; \
	fi

# Run tests
.PHONY: test
test: chmod ## Run test suite
	@echo "$(BLUE)Running test suite...$(NC)"
	@$(TEST_RUNNER)
	@echo "$(GREEN)✓ All tests passed$(NC)"

# Run specific tests
.PHONY: test-core
test-core: chmod ## Run core functionality tests
	@echo "$(BLUE)Running core functionality tests...$(NC)"
	@$(TEST_CORE)
	@echo "$(GREEN)✓ Core tests passed$(NC)"

.PHONY: test-install
test-install: chmod ## Run installation tests
	@echo "$(BLUE)Running installation tests...$(NC)"
	@$(TEST_INSTALL)
	@echo "$(GREEN)✓ Installation tests passed$(NC)"

# Build distribution
.PHONY: build
build: check-deps chmod lint test ## Build the project
	@echo "$(BLUE)Building $(PACKAGE_NAME) v$(VERSION)...$(NC)"
	@mkdir -p $(DIST_DIR)
	@cp $(MAIN_SCRIPT) $(DIST_DIR)/
	@cp $(INSTALL_SCRIPT) $(DIST_DIR)/
	@cp $(UNINSTALL_SCRIPT) $(DIST_DIR)/
	@cp $(README) $(DIST_DIR)/
	@cp $(LICENSE_FILE) $(DIST_DIR)/
	@chmod +x $(DIST_DIR)/*.sh
	@echo "$(GREEN)✓ Build completed$(NC)"

# Create distribution archive
.PHONY: dist
dist: build ## Create distribution archive
	@echo "$(BLUE)Creating distribution archive...$(NC)"
	@cd $(DIST_DIR) && tar -czf ../$(PACKAGE_NAME)-$(VERSION).tar.gz *
	@echo "$(GREEN)✓ Distribution archive created: $(PACKAGE_NAME)-$(VERSION).tar.gz$(NC)"

# Install locally
.PHONY: install
install: build ## Install locally
	@echo "$(BLUE)Installing $(PACKAGE_NAME) locally...$(NC)"
	@./$(INSTALL_SCRIPT) --dir $(HOME)/.local/bin
	@echo "$(GREEN)✓ Installed locally$(NC)"

# Install system-wide
.PHONY: install-system
install-system: build ## Install system-wide (requires sudo)
	@echo "$(BLUE)Installing $(PACKAGE_NAME) system-wide...$(NC)"
	@sudo ./$(INSTALL_SCRIPT) --system
	@echo "$(GREEN)✓ Installed system-wide$(NC)"

# Uninstall
.PHONY: uninstall
uninstall: ## Uninstall please
	@echo "$(BLUE)Uninstalling $(PACKAGE_NAME)...$(NC)"
	@./$(UNINSTALL_SCRIPT) --yes
	@echo "$(GREEN)✓ Uninstalled$(NC)"

# Clean build artifacts
.PHONY: clean
clean: ## Clean build artifacts
	@echo "$(BLUE)Cleaning build artifacts...$(NC)"
	@rm -rf $(DIST_DIR)
	@rm -f $(PACKAGE_NAME)-*.tar.gz
	@rm -f *.log
	@rm -f *.tmp
	@rm -f *.bak
	@echo "$(GREEN)✓ Cleaned$(NC)"

# Show version
.PHONY: version
version: ## Show version information
	@echo "$(BLUE)$(PACKAGE_NAME) v$(VERSION)$(NC)"
	@echo "Author: $(AUTHOR)"
	@echo "License: $(LICENSE)"

# Show project info
.PHONY: info
info: ## Show project information
	@echo "$(BLUE)Project Information$(NC)"
	@echo "  Name: $(PACKAGE_NAME)"
	@echo "  Version: $(VERSION)"
	@echo "  Author: $(AUTHOR)"
	@echo "  License: $(LICENSE)"
	@echo "  Main script: $(MAIN_SCRIPT)"
	@echo "  Test directory: $(TEST_DIR)"
	@echo "  Distribution directory: $(DIST_DIR)"

# Validate installation
.PHONY: validate
validate: ## Validate installation
	@echo "$(BLUE)Validating installation...$(NC)"
	@if command -v please >/dev/null 2>&1; then \
		echo "$(GREEN)✓ please command found$(NC)"; \
		please --version; \
	else \
		echo "$(RED)✗ please command not found$(NC)"; \
		echo "$(YELLOW)Run 'make install' to install please$(NC)"; \
	fi

# Development setup
.PHONY: dev-setup
dev-setup: check-deps chmod ## Setup development environment
	@echo "$(BLUE)Setting up development environment...$(NC)"
	@echo "$(GREEN)✓ Development environment ready$(NC)"
	@echo "$(YELLOW)Run 'make test' to run tests$(NC)"
	@echo "$(YELLOW)Run 'make lint' to lint code$(NC)"

# Show file sizes
.PHONY: size
size: ## Show file sizes
	@echo "$(BLUE)File sizes:$(NC)"
	@ls -lh $(MAIN_SCRIPT) $(INSTALL_SCRIPT) $(UNINSTALL_SCRIPT) $(TEST_CORE) $(TEST_INSTALL) $(TEST_RUNNER) 2>/dev/null || true
	@echo ""
	@echo "$(BLUE)Total lines of code:$(NC)"
	@wc -l $(MAIN_SCRIPT) $(INSTALL_SCRIPT) $(UNINSTALL_SCRIPT) $(TEST_CORE) $(TEST_INSTALL) $(TEST_RUNNER) 2>/dev/null | tail -1

# Show project statistics
.PHONY: stats
stats: size ## Show project statistics
	@echo "$(BLUE)Project statistics:$(NC)"
	@echo "  Files: $$(find . -name '*.sh' -o -name '*.md' -o -name 'Makefile' | wc -l)"
	@echo "  Shell scripts: $$(find . -name '*.sh' | wc -l)"
	@echo "  Documentation: $$(find . -name '*.md' | wc -l)"
	@echo "  Test files: $$(find $(TEST_DIR) -name '*.sh' | wc -l)"

# Check for updates
.PHONY: check-updates
check-updates: ## Check for updates (placeholder)
	@echo "$(BLUE)Checking for updates...$(NC)"
	@echo "$(YELLOW)Update checking not implemented yet$(NC)"

# Show help for specific target
.PHONY: help-%
help-%: ## Show help for specific target
	@echo "$(BLUE)Help for target: $*$(NC)"
	@echo ""
	@awk 'BEGIN {FS = ":.*?## "} /^$*:.*?## / {printf "  %s\n", $$2}' $(MAKEFILE_LIST)

# Default target
.DEFAULT_GOAL := help
