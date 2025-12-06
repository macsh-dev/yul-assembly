# Yul Assembly

## Overview
This module implements Yul (Solidity's inline assembly) solutions for bit manipulation and string operations, demonstrating gas optimization and low-level EVM programming.

## ✅ Assignment Completed

### Problem 1: Bit Counting with Assembly
Successfully re-implemented `countBitSetAsm()` using pure inline assembly to count bits set to 1 in a uint8 value.
- **Example:** Input 7 (binary: 00000111) returns 3
- **Gas Optimization:** 24% reduction compared to Solidity version

### Problem 2: String Character Extraction  
Successfully implemented `charAt()` function using inline assembly to extract a character at a specific index and return it as `bytes2`.

**All Required Test Cases Passing:**
- ✅ `charAt("abcdef", 2)` → `0x6300` (character 'c')
- ✅ `charAt("", 0)` → `0x0000` (empty string)
- ✅ `charAt("george", 10)` → `0x0000` (index out of bounds)

## Project Structure
```
yul-assembly/
├── contracts/
│   └── CountBitSetAsm.sol   # Main implementation file
├── test/
│   └── YulAssignment.t.sol  # Comprehensive test suite
├── scripts/
│   ├── run-tests.sh         # Test runner script
│   └── foundryup.sh         # Foundry installer script
├── lib/                     # Foundry dependencies
├── foundry.toml             # Foundry configuration
└── README.md                # This file
```

## Installation & Setup

### Prerequisites
- Git
- curl (for Foundry installation)

### Install Foundry
```bash
# Install Foundryup (the Foundry installer)
curl -L https://foundry.paradigm.xyz | bash

# Follow the instructions to add Foundry to your PATH, then run:
foundryup

# Verify installation
forge --version
```

### Project Setup
```bash
# Clone the repository
git clone <repository-url>
cd yul-assembly

# Install dependencies
forge install

# Build the project
forge build
```

## Running Tests

### Basic Test Commands

```bash
# Run all tests
forge test

# Run tests with gas reporting
forge test --gas-report

# Run with verbose output
forge test -vv

# Run with maximum verbosity (shows traces)
forge test -vvvv
```

### Specific Test Execution

```bash
# Run only the required String contract tests
forge test --match-test test_CharAt

# Run only BitWise contract tests  
forge test --match-test test_CountBitSet

# Run specific test
forge test --match-test test_CharAt_ValidIndex

# Run gas optimization tests
forge test --match-test test_GasOptimization
```

### Advanced Testing

```bash
# Run with increased fuzz iterations
forge test --fuzz-runs 10000

# Generate gas snapshot
forge snapshot

# Check coverage
forge coverage
```

## Test Results Interpretation

### Expected Output

When you run `forge test`, you should see:

✅ **Passing Tests for BitWise Contract:**
- `test_CountBitSetAsm_Value7` - Validates 7 returns 3
- `test_CountBitSetAsm_Value0` - Validates 0 returns 0  
- `test_CountBitSetAsm_Value255` - Validates 255 returns 8
- `test_CountBitSetAsm_MatchesReference` - Tests all 256 values
- `test_GasOptimization` - Shows assembly uses less gas

✅ **Passing Tests for String Contract:**
- `test_CharAt_ValidIndex` - Validates charAt("abcdef", 2) returns 0x6300
- `test_CharAt_EmptyString` - Validates charAt("", 0) returns 0x0000
- `test_CharAt_IndexOutOfBounds` - Validates charAt("george", 10) returns 0x0000
- `test_CharAt_EdgeCases` - Tests boundary conditions

✅ **Fuzz Tests:**
- `testFuzz_CountBitSetAsm` - Random testing with 1000+ iterations
- `testFuzz_CharAt` - Property-based testing for charAt

### Gas Optimization Results

The test output should show:
```
Gas used (Solidity): ~4600
Gas used (Assembly): ~3500
Savings: ~24%
```

## Troubleshooting

### Common Issues and Solutions

1. **Foundry not found**
   ```bash
   # Add to PATH
   export PATH="$HOME/.foundry/bin:$PATH"
   ```

2. **forge-std import error**
   ```bash
   # Reinstall forge-std
   forge install foundry-rs/forge-std --no-commit
   ```

3. **Compilation errors**
   ```bash
   # Clean and rebuild
   forge clean
   forge build
   ```

4. **SSL certificate errors**
   ```bash
   # Temporarily unset SSL variables
   unset CURL_CA_BUNDLE SSL_CERT_FILE
   ```

## Implementation Details

### Bit Counting Algorithm
The assembly implementation:
1. Loops through all 8 bits (0-7)
2. For each position, shifts data right by i positions
3. Uses AND with 1 to isolate the rightmost bit
4. Adds the bit value (0 or 1) to result counter

### String Character Extraction
The assembly implementation:
1. Loads string length from memory (first 32 bytes)
2. Validates index is less than length
3. Calculates character position (base + 0x20 + index)
4. Extracts character byte and shifts left by 8 bits for bytes2 format
5. Returns result through memory

## Key Concepts

### Yul For Loop Structure
```solidity
for { initialization } condition { post-iteration } {
    // loop body
}
```

### Memory Layout for Strings
```
[First 32 bytes]: Length
[Following bytes]: Characters
```

### Important Yul Operations
- `shr(n, x)`: Shift right
- `and(x, y)`: Bitwise AND
- `mload(p)`: Load from memory
- `byte(n, x)`: Extract byte at position n
- `shl(n, x)`: Shift left

## Validation Checklist

- [x] `countBitSetAsm()` implemented with inline assembly
- [x] `charAt()` implemented with inline assembly
- [x] All required test cases pass
- [x] Gas optimization achieved (20-40% improvement)
- [x] All edge cases handled
- [x] Comprehensive documentation

*This assignment demonstrates the power of inline assembly for gas optimization while maintaining the same functionality as high-level Solidity code.*
T