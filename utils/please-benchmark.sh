#!/bin/bash
# please-benchmark — Performance Benchmarking Tool
# MIT © Mehmet T. AKALIN

set -euo pipefail

# Configuration
BENCHMARK_DIR="${PLEASE_BENCHMARK_DIR:-$HOME/.config/please/benchmark}"
BENCHMARK_LOG="$BENCHMARK_DIR/benchmark.log"
RESULTS_FILE="$BENCHMARK_DIR/results.json"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Print colored output
print_info() { echo -e "${BLUE}ℹ $1${NC}"; }
print_success() { echo -e "${GREEN}✓ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠ $1${NC}"; }
print_error() { echo -e "${RED}✗ $1${NC}"; }

# Initialize benchmarking
init_benchmark() {
    print_info "Initializing please benchmarking..."
    
    # Create benchmark directory
    mkdir -p "$BENCHMARK_DIR"
    
    # Create results file if it doesn't exist
    if [[ ! -f "$RESULTS_FILE" ]]; then
        cat > "$RESULTS_FILE" << 'EOF'
{
  "version": "1.0.0",
  "created": "$(date -Iseconds)",
  "benchmarks": [],
  "total_benchmarks": 0,
  "average_execution_time": 0,
  "fastest_execution": 0,
  "slowest_execution": 0,
  "last_updated": "$(date -Iseconds)"
}
EOF
        print_success "Results file created: $RESULTS_FILE"
    else
        print_warning "Results file already exists: $RESULTS_FILE"
    fi
    
    print_success "Benchmarking initialized successfully"
}

# Benchmark please script execution
benchmark_please() {
    local iterations="${1:-100}"
    local command="${2:-"--version"}"
    
    print_info "Benchmarking please script execution ($iterations iterations)..."
    
    local times=()
    local total_time=0
    
    for ((i=1; i<=iterations; i++)); do
        local start_time
        start_time=$(date +%s.%N)
        
        # Execute please command
        if command -v please >/dev/null 2>&1; then
            please $command >/dev/null 2>&1
        else
            ./please.sh $command >/dev/null 2>&1
        fi
        
        local end_time
        end_time=$(date +%s.%N)
        local execution_time
        execution_time=$(echo "$end_time - $start_time" | bc -l)
        
        times+=("$execution_time")
        total_time=$(echo "$total_time + $execution_time" | bc -l)
        
        # Progress indicator
        if [[ $((i % 10)) -eq 0 ]]; then
            echo -n "."
        fi
    done
    
    echo ""
    
    # Calculate statistics
    local average_time
    average_time=$(echo "scale=6; $total_time / $iterations" | bc -l)
    
    local min_time
    min_time=$(printf '%s\n' "${times[@]}" | sort -n | head -1)
    
    local max_time
    max_time=$(printf '%s\n' "${times[@]}" | sort -n | tail -1)
    
    # Store results
    local benchmark_id
    benchmark_id=$(date +%Y%m%d-%H%M%S)
    
    local result
    result=$(jq --arg id "$benchmark_id" \
               --arg command "$command" \
               --arg iterations "$iterations" \
               --arg average_time "$average_time" \
               --arg min_time "$min_time" \
               --arg max_time "$max_time" \
               --arg total_time "$total_time" \
               --arg timestamp "$(date -Iseconds)" \
               '.benchmarks += [{
                 id: $id,
                 command: $command,
                 iterations: ($iterations | tonumber),
                 average_time: ($average_time | tonumber),
                 min_time: ($min_time | tonumber),
                 max_time: ($max_time | tonumber),
                 total_time: ($total_time | tonumber),
                 timestamp: $timestamp
               }] |
               .total_benchmarks = (.benchmarks | length) |
               .average_execution_time = (.benchmarks | map(.average_time) | add / length) |
               .fastest_execution = (.benchmarks | map(.min_time) | min) |
               .slowest_execution = (.benchmarks | map(.max_time) | max) |
               .last_updated = $timestamp' \
               "$RESULTS_FILE")
    
    echo "$result" > "$RESULTS_FILE"
    
    # Log benchmark
    echo "$(date -Iseconds): Benchmark completed - Command: $command, Iterations: $iterations, Average: ${average_time}s" >> "$BENCHMARK_LOG"
    
    print_success "Benchmark completed"
    echo "  Command: $command"
    echo "  Iterations: $iterations"
    echo "  Average time: ${average_time}s"
    echo "  Min time: ${min_time}s"
    echo "  Max time: ${max_time}s"
    echo "  Total time: ${total_time}s"
}

# Benchmark permission detection
benchmark_permission_detection() {
    local iterations="${1:-1000}"
    
    print_info "Benchmarking permission detection ($iterations iterations)..."
    
    local start_time
    start_time=$(date +%s.%N)
    
    # Source please script for functions
    if [[ -f "./please.sh" ]]; then
        source ./please.sh
    fi
    
    for ((i=1; i<=iterations; i++)); do
        # Test different exit codes
        __please_is_perm_error 0 "ls -la" >/dev/null 2>&1
        __please_is_perm_error 1 "ls -la" >/dev/null 2>&1
        __please_is_perm_error 126 "mkdir /etc/test" >/dev/null 2>&1
        __please_is_perm_error 13 "chmod +x file" >/dev/null 2>&1
        
        # Progress indicator
        if [[ $((i % 100)) -eq 0 ]]; then
            echo -n "."
        fi
    done
    
    echo ""
    
    local end_time
    end_time=$(date +%s.%N)
    local execution_time
    execution_time=$(echo "$end_time - $start_time" | bc -l)
    
    local average_time
    average_time=$(echo "scale=6; $execution_time / $iterations" | bc -l)
    
    print_success "Permission detection benchmark completed"
    echo "  Iterations: $iterations"
    echo "  Total time: ${execution_time}s"
    echo "  Average time per check: ${average_time}s"
}

# Benchmark shell integration
benchmark_shell_integration() {
    local iterations="${1:-100}"
    
    print_info "Benchmarking shell integration ($iterations iterations)..."
    
    local start_time
    start_time=$(date +%s.%N)
    
    for ((i=1; i<=iterations; i++)); do
        # Test function availability
        type please >/dev/null 2>&1
        type __please_trap >/dev/null 2>&1
        type __please_is_perm_error >/dev/null 2>&1
        
        # Progress indicator
        if [[ $((i % 10)) -eq 0 ]]; then
            echo -n "."
        fi
    done
    
    echo ""
    
    local end_time
    end_time=$(date +%s.%N)
    local execution_time
    execution_time=$(echo "$end_time - $start_time" | bc -l)
    
    local average_time
    average_time=$(echo "scale=6; $execution_time / $iterations" | bc -l)
    
    print_success "Shell integration benchmark completed"
    echo "  Iterations: $iterations"
    echo "  Total time: ${execution_time}s"
    echo "  Average time per check: ${average_time}s"
}

# Benchmark memory usage
benchmark_memory() {
    local iterations="${1:-100}"
    
    print_info "Benchmarking memory usage ($iterations iterations)..."
    
    local memory_usage=()
    
    for ((i=1; i<=iterations; i++)); do
        # Get memory usage before
        local mem_before
        mem_before=$(ps -o rss= -p $$ 2>/dev/null || echo "0")
        
        # Execute please command
        if command -v please >/dev/null 2>&1; then
            please --version >/dev/null 2>&1
        else
            ./please.sh --version >/dev/null 2>&1
        fi
        
        # Get memory usage after
        local mem_after
        mem_after=$(ps -o rss= -p $$ 2>/dev/null || echo "0")
        
        local mem_diff
        mem_diff=$((mem_after - mem_before))
        memory_usage+=("$mem_diff")
        
        # Progress indicator
        if [[ $((i % 10)) -eq 0 ]]; then
            echo -n "."
        fi
    done
    
    echo ""
    
    # Calculate memory statistics
    local total_memory
    total_memory=$(printf '%s\n' "${memory_usage[@]}" | awk '{sum+=$1} END {print sum}')
    local average_memory
    average_memory=$(echo "scale=2; $total_memory / $iterations" | bc -l)
    local max_memory
    max_memory=$(printf '%s\n' "${memory_usage[@]}" | sort -n | tail -1)
    local min_memory
    min_memory=$(printf '%s\n' "${memory_usage[@]}" | sort -n | head -1)
    
    print_success "Memory usage benchmark completed"
    echo "  Iterations: $iterations"
    echo "  Average memory usage: ${average_memory}KB"
    echo "  Min memory usage: ${min_memory}KB"
    echo "  Max memory usage: ${max_memory}KB"
}

# Run comprehensive benchmark
run_comprehensive_benchmark() {
    local iterations="${1:-100}"
    
    print_info "Running comprehensive please benchmark..."
    echo ""
    
    # Benchmark please script execution
    benchmark_please "$iterations" "--version"
    echo ""
    
    # Benchmark permission detection
    benchmark_permission_detection "$((iterations * 10))"
    echo ""
    
    # Benchmark shell integration
    benchmark_shell_integration "$iterations"
    echo ""
    
    # Benchmark memory usage
    benchmark_memory "$iterations"
    echo ""
    
    print_success "Comprehensive benchmark completed"
}

# Show benchmark results
show_results() {
    if [[ ! -f "$RESULTS_FILE" ]]; then
        print_error "Results file not found. Run 'please-benchmark init' first."
        exit 1
    fi
    
    print_info "please Benchmark Results"
    echo ""
    
    local total_benchmarks
    total_benchmarks=$(jq '.total_benchmarks' "$RESULTS_FILE")
    local average_execution_time
    average_execution_time=$(jq '.average_execution_time' "$RESULTS_FILE")
    local fastest_execution
    fastest_execution=$(jq '.fastest_execution' "$RESULTS_FILE")
    local slowest_execution
    slowest_execution=$(jq '.slowest_execution' "$RESULTS_FILE")
    
    echo "📊 Summary:"
    echo "  Total benchmarks: $total_benchmarks"
    echo "  Average execution time: ${average_execution_time}s"
    echo "  Fastest execution: ${fastest_execution}s"
    echo "  Slowest execution: ${slowest_execution}s"
    echo ""
    
    echo "🔍 Recent Benchmarks:"
    jq -r '.benchmarks | .[] | "  \(.timestamp): \(.command) - \(.average_time)s (\(.iterations) iterations)"' "$RESULTS_FILE" | tail -10
}

# Export benchmark results
export_results() {
    local format="${1:-json}"
    local output_file="${2:-please-benchmark-$(date +%Y%m%d-%H%M%S).$format}"
    
    if [[ ! -f "$RESULTS_FILE" ]]; then
        print_error "Results file not found"
        exit 1
    fi
    
    print_info "Exporting benchmark results to $output_file"
    
    case "$format" in
        json)
            cp "$RESULTS_FILE" "$output_file"
            ;;
        csv)
            # Convert to CSV format
            echo "timestamp,command,iterations,average_time,min_time,max_time,total_time" > "$output_file"
            jq -r '.benchmarks | .[] | "\(.timestamp),\(.command),\(.iterations),\(.average_time),\(.min_time),\(.max_time),\(.total_time)"' "$RESULTS_FILE" >> "$output_file"
            ;;
        txt)
            show_results > "$output_file"
            ;;
        *)
            print_error "Unsupported format: $format"
            exit 1
            ;;
    esac
    
    print_success "Benchmark results exported to $output_file"
}

# Reset benchmark results
reset_results() {
    if [[ "${FORCE:-0}" != "1" ]]; then
        print_warning "This will reset all benchmark results."
        read -p "Are you sure? [y/N]: " -r
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_info "Reset cancelled"
            exit 0
        fi
    fi
    
    print_info "Resetting benchmark results..."
    
    # Backup current results
    if [[ -f "$RESULTS_FILE" ]]; then
        cp "$RESULTS_FILE" "${RESULTS_FILE}.backup.$(date +%Y%m%d-%H%M%S)"
    fi
    
    # Remove current results
    rm -f "$RESULTS_FILE"
    
    # Reinitialize
    init_benchmark
    
    print_success "Benchmark results reset successfully"
}

# Show help
show_help() {
    cat << 'EOF'
please-benchmark — Performance Benchmarking Tool

USAGE:
    please-benchmark [COMMAND] [OPTIONS]

COMMANDS:
    init                    Initialize benchmarking
    please [ITERATIONS]      Benchmark please script execution
    permission [ITERATIONS] Benchmark permission detection
    shell [ITERATIONS]       Benchmark shell integration
    memory [ITERATIONS]      Benchmark memory usage
    comprehensive [ITERATIONS] Run comprehensive benchmark
    results                  Show benchmark results
    export [FORMAT] [FILE]   Export benchmark results
    reset                    Reset all benchmark results
    help                     Show this help

OPTIONS:
    -h, --help             Show this help message
    -v, --verbose           Verbose output
    -f, --force             Force operation

FORMATS:
    json                    JSON format (default)
    csv                     CSV format
    txt                     Text format

EXAMPLES:
    please-benchmark init
    please-benchmark please 100
    please-benchmark comprehensive 50
    please-benchmark export csv results.csv

For more information, see: https://github.com/makalin/please
EOF
}

# Main function
main() {
    local command="${1:-help}"
    shift || true
    
    case "$command" in
        init)
            init_benchmark
            ;;
        please)
            benchmark_please "$@"
            ;;
        permission)
            benchmark_permission_detection "$@"
            ;;
        shell)
            benchmark_shell_integration "$@"
            ;;
        memory)
            benchmark_memory "$@"
            ;;
        comprehensive)
            run_comprehensive_benchmark "$@"
            ;;
        results)
            show_results
            ;;
        export)
            export_results "$@"
            ;;
        reset)
            reset_results
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            print_error "Unknown command: $command"
            show_help
            exit 1
            ;;
    esac
}

# Parse arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        -v|--verbose)
            VERBOSE=1
            shift
            ;;
        -f|--force)
            FORCE=1
            shift
            ;;
        *)
            break
            ;;
    esac
done

# Run main function
main "$@"
