#!/bin/bash

# Module 10 - Yul Assembly Test Runner Script
# This script provides various test execution profiles for comprehensive validation

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_color() {
    color=$1
    message=$2
    echo -e "${color}${message}${NC}"
}

# Function to print section header
print_header() {
    echo ""
    print_color "$BLUE" "============================================"
    print_color "$BLUE" "$1"
    print_color "$BLUE" "============================================"
    echo ""
}

# Function to run tests with specific options
run_test() {
    test_name=$1
    test_command=$2
    
    print_color "$YELLOW" "Running: $test_name"
    echo "Command: $test_command"
    echo ""
    
    if eval "$test_command"; then
        print_color "$GREEN" "✓ $test_name completed successfully"
    else
        print_color "$RED" "✗ $test_name failed"
        exit 1
    fi
}

# Main menu
show_menu() {
    print_header "Module 10 - Yul Assembly Test Suite"
    echo "Select test profile to run:"
    echo ""
    echo "1) Quick Test - Basic validation"
    echo "2) Unit Tests - All unit tests with gas report"
    echo "3) Fuzz Tests - Standard fuzz testing (1,000 runs)"
    echo "4) Intensive Fuzz - Extended fuzz testing (10,000 runs)"
    echo "5) Gas Analysis - Detailed gas optimization report"
    echo "6) Integration Tests - Cross-contract tests only"
    echo "7) Coverage Report - Generate test coverage"
    echo "8) Full Suite - Complete test suite with all checks"
    echo "9) CI Profile - Continuous integration profile"
    echo "0) Exit"
    echo ""
    read -p "Enter choice [0-9]: " choice
}

# Process user choice
case_choice() {
    case $choice in
        1)
            print_header "Quick Test"
            run_test "Quick validation" "forge test --match-test test_Required -vv"
            ;;
        2)
            print_header "Unit Tests with Gas Report"
            run_test "BitWise unit tests" "forge test --match-path test/BitWiseTest.t.sol --gas-report -vv"
            run_test "String unit tests" "forge test --match-path test/StringTest.t.sol --gas-report -vv"
            ;;
        3)
            print_header "Fuzz Tests (1,000 runs)"
            run_test "Standard fuzz testing" "forge test --match-test testFuzz -vv"
            ;;
        4)
            print_header "Intensive Fuzz Tests (10,000 runs)"
            run_test "Intensive fuzz testing" "forge test --match-test testFuzz --profile ci -vv"
            ;;
        5)
            print_header "Gas Optimization Analysis"
            run_test "Gas optimization tests" "forge test --match-test test_GasOptimization --gas-report -vvv"
            run_test "Gas comparison" "forge test --match-test test_Performance --gas-report -vvv"
            ;;
        6)
            print_header "Integration Tests"
            run_test "Integration tests" "forge test --match-path test/IntegrationTest.t.sol -vv"
            ;;
        7)
            print_header "Coverage Report"
            run_test "Coverage generation" "forge coverage --report summary"
            echo ""
            print_color "$YELLOW" "For detailed coverage report, run:"
            echo "forge coverage --report lcov"
            echo "genhtml lcov.info --output-dir coverage"
            ;;
        8)
            print_header "Full Test Suite"
            run_test "All tests with gas report" "forge test --gas-report -vv"
            run_test "Coverage check" "forge coverage --report summary"
            ;;
        9)
            print_header "CI Profile"
            run_test "CI test suite" "forge test --profile ci --gas-report -vv"
            ;;
        0)
            print_color "$YELLOW" "Exiting..."
            exit 0
            ;;
        *)
            print_color "$RED" "Invalid choice. Please select 0-9."
            ;;
    esac
}

# Check if forge is installed
if ! command -v forge &> /dev/null; then
    print_color "$RED" "Error: Forge is not installed or not in PATH"
    echo "Please install Foundry: curl -L https://foundry.paradigm.xyz | bash"
    exit 1
fi

# Main execution
if [ "$#" -eq 0 ]; then
    # Interactive mode
    while true; do
        show_menu
        case_choice
        echo ""
        read -p "Press Enter to continue..."
    done
else
    # Command line mode
    case $1 in
        quick)
            choice=1
            case_choice
            ;;
        unit)
            choice=2
            case_choice
            ;;
        fuzz)
            choice=3
            case_choice
            ;;
        intensive)
            choice=4
            case_choice
            ;;
        gas)
            choice=5
            case_choice
            ;;
        integration)
            choice=6
            case_choice
            ;;
        coverage)
            choice=7
            case_choice
            ;;
        full)
            choice=8
            case_choice
            ;;
        ci)
            choice=9
            case_choice
            ;;
        *)
            print_color "$RED" "Unknown command: $1"
            echo "Available commands: quick, unit, fuzz, intensive, gas, integration, coverage, full, ci"
            exit 1
            ;;
    esac
fi