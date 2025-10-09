#!/bin/bash
# please — Installation Test Suite
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Test configuration
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$TEST_DIR")"
INSTALL_SCRIPT="$PROJECT_DIR/install.sh"
UNINSTALL_SCRIPT="$PROJECT_DIR/uninstall.sh"
PLEASE_SCRIPT="$PROJECT_DIR/please.sh"
TEST_TMP_DIR=""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0

# Print colored output
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }

# Test assertion
assert() {
    local test_name="$1"
    local condition="$2"
    local message="${3:-}"
    
    ((TESTS_RUN++))
    
    if eval "$condition"; then
        print_success "$test_name"
        ((TESTS_PASSED++))
        return 0
    else
        print_error "$test_name${message:+: $message}"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Test that a command succeeds
assert_success() {
    local test_name="$1"
    local command="$2"
    local message="${3:-}"
    
    ((TESTS_RUN++))
    
    if eval "$command" >/dev/null 2>&1; then
        print_success "$test_name"
        ((TESTS_PASSED++))
        return 0
    else
        print_error "$test_name${message:+: $message}"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Test that a command fails
assert_failure() {
    local test_name="$1"
    local command="$2"
    local message="${3:-}"
    
    ((TESTS_RUN++))
    
    if ! eval "$command" >/dev/null 2>&1; then
        print_success "$test_name"
        ((TESTS_PASSED++))
        return 0
    else
        print_error "$test_name${message:+: $message}"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Test that output contains expected text
assert_contains() {
    local test_name="$1"
    local command="$2"
    local expected="$3"
    local message="${4:-}"
    
    ((TESTS_RUN++))
    
    local output
    output=$(eval "$command" 2>&1 || true)
    
    if echo "$output" | grep -q "$expected"; then
        print_success "$test_name"
        ((TESTS_PASSED++))
        return 0
    else
        print_error "$test_name${message:+: $message}"
        print_error "Expected: $expected"
        print_error "Got: $output"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Setup test environment
setup_test_env() {
    print_info "Setting up test environment..."
    
    # Create temporary directory
    TEST_TMP_DIR=$(mktemp -d)
    cd "$TEST_TMP_DIR"
    
    # Create test home directory
    export TEST_HOME="$TEST_TMP_DIR/home"
    mkdir -p "$TEST_HOME"
    
    # Create test shell RC file
    export TEST_RC="$TEST_HOME/.bashrc"
    touch "$TEST_RC"
    
    print_success "Test environment ready"
}

# Cleanup test environment
cleanup_test_env() {
    if [[ -n "$TEST_TMP_DIR" && -d "$TEST_TMP_DIR" ]]; then
        cd "$PROJECT_DIR"
        rm -rf "$TEST_TMP_DIR"
        print_info "Test environment cleaned up"
    fi
}

# Test install script help
test_install_help() {
    print_info "Testing install script help..."
    
    assert_success "Install script help works" \
        "bash '$INSTALL_SCRIPT' --help"
    
    assert_contains "Install script help contains usage" \
        "bash '$INSTALL_SCRIPT' --help" \
        "USAGE:"
}

# Test uninstall script help
test_uninstall_help() {
    print_info "Testing uninstall script help..."
    
    assert_success "Uninstall script help works" \
        "bash '$UNINSTALL_SCRIPT' --help"
    
    assert_contains "Uninstall script help contains usage" \
        "bash '$UNINSTALL_SCRIPT' --help" \
        "USAGE:"
}

# Test install script validation
test_install_validation() {
    print_info "Testing install script validation..."
    
    # Test with invalid directory
    assert_failure "Install script fails with invalid directory" \
        "bash '$INSTALL_SCRIPT' --dir /nonexistent/directory"
    
    # Test with invalid RC file
    assert_failure "Install script fails with invalid RC file" \
        "bash '$INSTALL_SCRIPT' --rc /nonexistent/rc"
}

# Test basic installation
test_basic_installation() {
    print_info "Testing basic installation..."
    
    local install_dir="$TEST_TMP_DIR/bin"
    local rc_file="$TEST_RC"
    
    # Install please
    assert_success "Install script runs successfully" \
        "bash '$INSTALL_SCRIPT' --dir '$install_dir' --rc '$rc_file' --yes"
    
    # Check if please script was installed
    assert "Please script is installed" \
        '[[ -f "$install_dir/please" ]]'
    
    # Check if script is executable
    assert "Please script is executable" \
        '[[ -x "$install_dir/please" ]]'
    
    # Check if RC file was modified
    assert "RC file contains please configuration" \
        'grep -q "source.*please" "$rc_file"'
}

# Test installation with existing file
test_force_installation() {
    print_info "Testing force installation..."
    
    local install_dir="$TEST_TMP_DIR/bin"
    local rc_file="$TEST_RC"
    
    # Create existing installation
    mkdir -p "$install_dir"
    echo "#!/bin/bash" > "$install_dir/please"
    chmod +x "$install_dir/please"
    
    # Try to install without force (should fail)
    assert_failure "Install fails without force on existing file" \
        "bash '$INSTALL_SCRIPT' --dir '$install_dir' --rc '$rc_file' --yes"
    
    # Try to install with force (should succeed)
    assert_success "Install succeeds with force on existing file" \
        "bash '$INSTALL_SCRIPT' --dir '$install_dir' --rc '$rc_file' --force --yes"
}

# Test uninstallation
test_uninstallation() {
    print_info "Testing uninstallation..."
    
    local install_dir="$TEST_TMP_DIR/bin"
    local rc_file="$TEST_RC"
    
    # First install
    bash "$INSTALL_SCRIPT" --dir "$install_dir" --rc "$rc_file" --yes >/dev/null 2>&1
    
    # Then uninstall
    assert_success "Uninstall script runs successfully" \
        "bash '$UNINSTALL_SCRIPT' --dir '$install_dir' --rc '$rc_file' --yes"
    
    # Check if please script was removed
    assert "Please script is removed" \
        '[[ ! -f "$install_dir/please" ]]'
    
    # Check if RC file was cleaned
    assert "RC file is cleaned" \
        '! grep -q "source.*please" "$rc_file"'
}

# Test installation detection
test_installation_detection() {
    print_info "Testing installation detection..."
    
    local install_dir="$TEST_TMP_DIR/bin"
    local rc_file="$TEST_RC"
    
    # Install please
    bash "$INSTALL_SCRIPT" --dir "$install_dir" --rc "$rc_file" --yes >/dev/null 2>&1
    
    # Test that uninstall script can find the installation
    assert_contains "Uninstall script finds installation" \
        "bash '$UNINSTALL_SCRIPT' --yes" \
        "please installation"
}

# Test system-wide installation (mock)
test_system_wide_installation() {
    print_info "Testing system-wide installation (mock)..."
    
    # Test that system-wide installation requires root
    assert_failure "System-wide installation fails without root" \
        "bash '$INSTALL_SCRIPT' --system --yes"
    
    # Test that system-wide uninstallation requires root
    assert_failure "System-wide uninstallation fails without root" \
        "bash '$UNINSTALL_SCRIPT' --system --yes"
}

# Test configuration options
test_configuration_options() {
    print_info "Testing configuration options..."
    
    local install_dir="$TEST_TMP_DIR/bin"
    local rc_file="$TEST_RC"
    
    # Test with custom directory
    assert_success "Install with custom directory works" \
        "bash '$INSTALL_SCRIPT' --dir '$install_dir' --rc '$rc_file' --yes"
    
    # Test with custom RC file
    local custom_rc="$TEST_TMP_DIR/custom_rc"
    assert_success "Install with custom RC file works" \
        "bash '$INSTALL_SCRIPT' --dir '$install_dir' --rc '$custom_rc' --yes"
    
    # Check if custom RC file was created and configured
    assert "Custom RC file was created" \
        '[[ -f "$custom_rc" ]]'
    
    assert "Custom RC file contains please configuration" \
        'grep -q "source.*please" "$custom_rc"'
}

# Test error handling
test_error_handling() {
    print_info "Testing error handling..."
    
    # Test with missing please.sh
    local temp_install="$TEST_TMP_DIR/install_temp"
    cp "$INSTALL_SCRIPT" "$temp_install"
    
    # Modify the script to point to non-existent please.sh
    sed -i 's|please\.sh|nonexistent.sh|g' "$temp_install"
    
    assert_failure "Install fails with missing please.sh" \
        "bash '$temp_install' --dir '$TEST_TMP_DIR/bin' --yes"
}

# Test verbose output
test_verbose_output() {
    print_info "Testing verbose output..."
    
    local install_dir="$TEST_TMP_DIR/bin"
    local rc_file="$TEST_RC"
    
    # Test verbose install
    assert_contains "Verbose install shows detailed output" \
        "bash '$INSTALL_SCRIPT' --dir '$install_dir' --rc '$rc_file' --verbose --yes" \
        "Installing please"
    
    # Test verbose uninstall
    assert_contains "Verbose uninstall shows detailed output" \
        "bash '$UNINSTALL_SCRIPT' --dir '$install_dir' --rc '$rc_file' --verbose --yes" \
        "Uninstalling please"
}

# Run all tests
run_tests() {
    print_info "Running please installation test suite..."
    echo ""
    
    setup_test_env
    
    # Run test categories
    test_install_help
    test_uninstall_help
    test_install_validation
    test_basic_installation
    test_force_installation
    test_uninstallation
    test_installation_detection
    test_system_wide_installation
    test_configuration_options
    test_error_handling
    test_verbose_output
    
    cleanup_test_env
    
    # Print results
    echo ""
    print_info "Test Results:"
    print_info "  Tests run: $TESTS_RUN"
    print_success "  Tests passed: $TESTS_PASSED"
    
    if [[ $TESTS_FAILED -gt 0 ]]; then
        print_error "  Tests failed: $TESTS_FAILED"
        echo ""
        print_error "Some tests failed. Please check the output above."
        exit 1
    else
        print_success "All tests passed!"
        exit 0
    fi
}

# Show help
show_help() {
    cat << 'EOF'
please — Installation Test Suite

USAGE:
    ./test_install.sh [OPTIONS]

OPTIONS:
    -h, --help          Show this help message
    -v, --verbose       Verbose output
    -t, --test TEST     Run specific test category

EXAMPLES:
    ./test_install.sh                    # Run all tests
    ./test_install.sh -t basic           # Run basic installation tests
    ./test_install.sh -v                 # Run with verbose output

For more information, see: https://github.com/makalin/please
EOF
}

# Main function
main() {
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -v|--verbose)
                set -x
                shift
                ;;
            -t|--test)
                # Run specific test (simplified for this example)
                print_info "Running specific test: $2"
                run_tests
                exit 0
                ;;
            *)
                print_error "Unknown option: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Run all tests
    run_tests
}

# Run main function
main "$@"
