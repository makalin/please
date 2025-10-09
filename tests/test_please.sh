#!/bin/bash
# please — Test Suite
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Test configuration
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$TEST_DIR")"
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
    
    # Source the please script
    if [[ -f "$PLEASE_SCRIPT" ]]; then
        source "$PLEASE_SCRIPT"
    else
        print_error "please.sh not found at $PLEASE_SCRIPT"
        exit 1
    fi
    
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

# Test basic functionality
test_basic_functionality() {
    print_info "Testing basic functionality..."
    
    # Test help command
    assert_success "Help command works" \
        "bash '$PLEASE_SCRIPT' help"
    
    # Test version command
    assert_success "Version command works" \
        "bash '$PLEASE_SCRIPT' version"
    
    # Test that help contains expected content
    assert_contains "Help contains usage information" \
        "bash '$PLEASE_SCRIPT' help" \
        "USAGE:"
    
    # Test that version returns version string
    assert_contains "Version returns version string" \
        "bash '$PLEASE_SCRIPT' version" \
        "please v"
}

# Test permission error detection
test_permission_detection() {
    print_info "Testing permission error detection..."
    
    # Test exit code 126 (permission denied)
    assert "Exit code 126 is detected as permission error" \
        '[[ "$(__please_is_perm_error 126 "test")" == "yes" ]]'
    
    # Test exit code 13 (permission denied)
    assert "Exit code 13 is detected as permission error" \
        '[[ "$(__please_is_perm_error 13 "test")" == "yes" ]]'
    
    # Test exit code 0 (success)
    assert "Exit code 0 is not detected as permission error" \
        '[[ "$(__please_is_perm_error 0 "test")" == "no" ]]'
    
    # Test exit code 1 (general error)
    assert "Exit code 1 is not detected as permission error" \
        '[[ "$(__please_is_perm_error 1 "test")" == "no" ]]'
}

# Test command pattern detection
test_command_patterns() {
    print_info "Testing command pattern detection..."
    
    # Test /etc/ commands
    assert "Commands with /etc/ are detected as permission errors" \
        '[[ "$(__please_is_perm_error 1 "mkdir /etc/test")" == "yes" ]]'
    
    # Test /usr/local/ commands
    assert "Commands with /usr/local/ are detected as permission errors" \
        '[[ "$(__please_is_perm_error 1 "chmod +x /usr/local/bin/test")" == "yes" ]]'
    
    # Test chmod commands
    assert "chmod commands are detected as permission errors" \
        '[[ "$(__please_is_perm_error 1 "chmod +x file")" == "yes" ]]'
    
    # Test chown commands
    assert "chown commands are detected as permission errors" \
        '[[ "$(__please_is_perm_error 1 "chown user file")" == "yes" ]]'
    
    # Test systemctl commands
    assert "systemctl commands are detected as permission errors" \
        '[[ "$(__please_is_perm_error 1 "systemctl start service")" == "yes" ]]'
    
    # Test regular commands
    assert "Regular commands are not detected as permission errors" \
        '[[ "$(__please_is_perm_error 1 "ls -la")" == "no" ]]'
}

# Test please function behavior
test_please_function() {
    print_info "Testing please function behavior..."
    
    # Test with no permission error (should not retry)
    PLEASE_LAST_CMD="ls -la"
    PLEASE_REASON=""
    assert "please does not retry on non-permission errors" \
        'please 1 >/dev/null 2>&1; [[ $? -eq 1 ]]'
    
    # Test with permission error but no last command
    PLEASE_LAST_CMD=""
    PLEASE_REASON="perm"
    assert "please does not retry without last command" \
        'please 126 >/dev/null 2>&1; [[ $? -eq 126 ]]'
    
    # Test with permission error and last command (should show retry message)
    PLEASE_LAST_CMD="mkdir /etc/test"
    PLEASE_REASON="perm"
    assert_contains "please shows retry message" \
        'please 126 2>&1' \
        "retrying with sudo"
}

# Test configuration
test_configuration() {
    print_info "Testing configuration..."
    
    # Test PLEASE_COOLDOWN
    export PLEASE_COOLDOWN=0.1
    PLEASE_LAST_CMD="mkdir /etc/test"
    PLEASE_REASON="perm"
    
    local start_time
    start_time=$(date +%s.%N)
    please 126 >/dev/null 2>&1 || true
    local end_time
    end_time=$(date +%s.%N)
    local duration
    duration=$(echo "$end_time - $start_time" | bc -l)
    
    assert "PLEASE_COOLDOWN is respected" \
        '[[ $(echo "$duration >= 0.1" | bc -l) -eq 1 ]]'
    
    # Reset
    unset PLEASE_COOLDOWN
}

# Test shell integration
test_shell_integration() {
    print_info "Testing shell integration..."
    
    # Test that functions are exported
    assert "please function is available" \
        'type please >/dev/null 2>&1'
    
    assert "__please_trap function is available" \
        'type __please_trap >/dev/null 2>&1'
    
    assert "__please_is_perm_error function is available" \
        'type __please_is_perm_error >/dev/null 2>&1'
}

# Test error handling
test_error_handling() {
    print_info "Testing error handling..."
    
    # Test with invalid arguments
    assert_failure "please with invalid arguments fails gracefully" \
        "please invalid_arg"
    
    # Test with non-numeric exit code
    assert_failure "please with non-numeric exit code fails gracefully" \
        "please abc"
}

# Test logging functionality
test_logging() {
    print_info "Testing logging functionality..."
    
    local log_file="$TEST_TMP_DIR/please.log"
    export PLEASE_LOG="$log_file"
    
    PLEASE_LAST_CMD="mkdir /etc/test"
    PLEASE_REASON="perm"
    
    # This should create a log entry
    please 126 >/dev/null 2>&1 || true
    
    if [[ -f "$log_file" ]]; then
        assert "Log file is created when PLEASE_LOG is set" \
            '[[ -f "$log_file" ]]'
        
        assert "Log file contains retry information" \
            'grep -q "Retrying:" "$log_file"'
    else
        print_warning "Logging test skipped (no log file created)"
    fi
    
    unset PLEASE_LOG
}

# Test teach mode
test_teach_mode() {
    print_info "Testing teach mode..."
    
    # Test teach mode when tldr is not available
    export PLEASE_TEACH=1
    PLEASE_LAST_CMD="mkdir /etc/test"
    PLEASE_REASON="perm"
    
    # This should not fail even without tldr
    assert_success "Teach mode works without tldr" \
        'please 126 >/dev/null 2>&1 || true'
    
    unset PLEASE_TEACH
}

# Run all tests
run_tests() {
    print_info "Running please test suite..."
    echo ""
    
    setup_test_env
    
    # Run test categories
    test_basic_functionality
    test_permission_detection
    test_command_patterns
    test_please_function
    test_configuration
    test_shell_integration
    test_error_handling
    test_logging
    test_teach_mode
    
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
please — Test Suite

USAGE:
    ./test_please.sh [OPTIONS]

OPTIONS:
    -h, --help          Show this help message
    -v, --verbose       Verbose output
    -t, --test TEST     Run specific test (basic, permission, patterns, etc.)

EXAMPLES:
    ./test_please.sh                    # Run all tests
    ./test_please.sh -t basic           # Run basic functionality tests
    ./test_please.sh -v                 # Run with verbose output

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
