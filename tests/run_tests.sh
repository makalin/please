#!/bin/bash
# please — Test Runner
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Test configuration
TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$TEST_DIR")"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TOTAL_TESTS=0
TOTAL_PASSED=0
TOTAL_FAILED=0

# Print colored output
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }

# Run a test suite
run_test_suite() {
    local test_name="$1"
    local test_script="$2"
    local description="${3:-$test_name}"
    
    print_info "Running $description..."
    echo ""
    
    if [[ -f "$test_script" ]]; then
        if bash "$test_script" "$@"; then
            print_success "$description completed successfully"
            ((TOTAL_PASSED++))
        else
            print_error "$description failed"
            ((TOTAL_FAILED++))
        fi
    else
        print_error "Test script not found: $test_script"
        ((TOTAL_FAILED++))
    fi
    
    ((TOTAL_TESTS++))
    echo ""
}

# Check dependencies
check_dependencies() {
    print_info "Checking test dependencies..."
    
    local missing_deps=()
    
    # Check for required commands
    for cmd in bash bc; do
        if ! command -v "$cmd" >/dev/null 2>&1; then
            missing_deps+=("$cmd")
        fi
    done
    
    if [[ ${#missing_deps[@]} -gt 0 ]]; then
        print_error "Missing dependencies: ${missing_deps[*]}"
        print_info "Please install the missing dependencies and try again"
        exit 1
    fi
    
    print_success "All dependencies available"
}

# Run all tests
run_all_tests() {
    print_info "Running please test suite..."
    echo ""
    
    check_dependencies
    
    # Run core functionality tests
    run_test_suite "core" "$TEST_DIR/test_please.sh" "Core Functionality Tests"
    
    # Run installation tests
    run_test_suite "install" "$TEST_DIR/test_install.sh" "Installation Tests"
    
    # Print summary
    echo ""
    print_info "Test Suite Summary:"
    print_info "  Total test suites: $TOTAL_TESTS"
    print_success "  Passed: $TOTAL_PASSED"
    
    if [[ $TOTAL_FAILED -gt 0 ]]; then
        print_error "  Failed: $TOTAL_FAILED"
        echo ""
        print_error "Some test suites failed. Please check the output above."
        exit 1
    else
        print_success "All test suites passed!"
        exit 0
    fi
}

# Run specific test suite
run_specific_test() {
    local test_name="$1"
    shift
    
    case "$test_name" in
        core|please)
            run_test_suite "core" "$TEST_DIR/test_please.sh" "Core Functionality Tests" "$@"
            ;;
        install|installation)
            run_test_suite "install" "$TEST_DIR/test_install.sh" "Installation Tests" "$@"
            ;;
        *)
            print_error "Unknown test suite: $test_name"
            print_info "Available test suites: core, install"
            exit 1
            ;;
    esac
}

# Show help
show_help() {
    cat << 'EOF'
please — Test Runner

USAGE:
    ./run_tests.sh [OPTIONS] [TEST_SUITE]

OPTIONS:
    -h, --help          Show this help message
    -v, --verbose       Verbose output
    -l, --list          List available test suites

TEST_SUITES:
    core                Run core functionality tests
    install             Run installation tests
    all                 Run all test suites (default)

EXAMPLES:
    ./run_tests.sh                      # Run all tests
    ./run_tests.sh core                 # Run core functionality tests
    ./run_tests.sh install              # Run installation tests
    ./run_tests.sh -v                   # Run with verbose output

For more information, see: https://github.com/makalin/please
EOF
}

# List available test suites
list_test_suites() {
    print_info "Available test suites:"
    echo ""
    echo "  core     - Core functionality tests (test_please.sh)"
    echo "  install  - Installation tests (test_install.sh)"
    echo ""
    print_info "Run './run_tests.sh <suite>' to run a specific test suite"
}

# Main function
main() {
    local test_suite="all"
    local verbose=0
    
    # Parse arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                exit 0
                ;;
            -v|--verbose)
                verbose=1
                shift
                ;;
            -l|--list)
                list_test_suites
                exit 0
                ;;
            all)
                test_suite="all"
                shift
                ;;
            core|please)
                test_suite="core"
                shift
                ;;
            install|installation)
                test_suite="install"
                shift
                ;;
            *)
                print_error "Unknown option or test suite: $1"
                show_help
                exit 1
                ;;
        esac
    done
    
    # Set verbose mode if requested
    if [[ $verbose -eq 1 ]]; then
        set -x
    fi
    
    # Run tests
    case "$test_suite" in
        all)
            run_all_tests
            ;;
        core|install)
            run_specific_test "$test_suite"
            ;;
        *)
            print_error "Unknown test suite: $test_suite"
            show_help
            exit 1
            ;;
    esac
}

# Run main function
main "$@"
