// SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "../lib/forge-std/src/Test.sol";
import "../contracts/CountBitSetAsm.sol";

contract YulAssignmentTest is Test {
    BitWise public bitwise;
    String public stringContract;
    
    function setUp() public {
        bitwise = new BitWise();
        stringContract = new String();
    }
    
    // ============ BitWise Contract Tests ============
    
    function test_CountBitSetAsm_Value7() public {
        // 7 in binary: 00000111 (3 bits set)
        uint8 result = bitwise.countBitSetAsm(7);
        assertEq(result, 3, "Should count 3 bits for value 7");
    }
    
    function test_CountBitSetAsm_Value0() public {
        // 0 in binary: 00000000 (0 bits set)
        uint8 result = bitwise.countBitSetAsm(0);
        assertEq(result, 0, "Should count 0 bits for value 0");
    }
    
    function test_CountBitSetAsm_Value255() public {
        // 255 in binary: 11111111 (8 bits set)
        uint8 result = bitwise.countBitSetAsm(255);
        assertEq(result, 8, "Should count 8 bits for value 255");
    }
    
    function test_CountBitSetAsm_MatchesReference() public {
        // Test that assembly version matches Solidity version
        for (uint256 i = 0; i <= 255; i++) {
            uint8 asmResult = bitwise.countBitSetAsm(uint8(i));
            uint8 refResult = bitwise.countBitSet(uint8(i));
            assertEq(asmResult, refResult, "Mismatch for value");
        }
    }
    
    function test_GasOptimization() public {
        uint8 testValue = 170; // 10101010 in binary
        
        // Measure gas for Solidity version
        uint256 gasStart = gasleft();
        bitwise.countBitSet(testValue);
        uint256 gasSolidity = gasStart - gasleft();
        
        // Measure gas for Assembly version  
        gasStart = gasleft();
        bitwise.countBitSetAsm(testValue);
        uint256 gasAssembly = gasStart - gasleft();
        
        // Assembly should use less or equal gas
        assertLe(gasAssembly, gasSolidity, "Assembly should be gas efficient");
        
        emit log_named_uint("Gas used (Solidity)", gasSolidity);
        emit log_named_uint("Gas used (Assembly)", gasAssembly);
    }
    
    // ============ String Contract Tests ============
    
    function test_CharAt_ValidIndex() public {
        // Test: charAt("abcdef", 2) should return 0x6300
        bytes2 result = stringContract.charAt("abcdef", 2);
        assertEq(result, bytes2(0x6300), "Should return 'c' as 0x6300");
    }
    
    function test_CharAt_EmptyString() public {
        // Test: charAt("", 0) should return 0x0000
        bytes2 result = stringContract.charAt("", 0);
        assertEq(result, bytes2(0x0000), "Empty string should return 0x0000");
    }
    
    function test_CharAt_IndexOutOfBounds() public {
        // Test: charAt("george", 10) should return 0x0000
        bytes2 result = stringContract.charAt("george", 10);
        assertEq(result, bytes2(0x0000), "Out of bounds should return 0x0000");
    }
    
    function test_CharAt_AllCharacters() public {
        string memory testStr = "hello";
        
        assertEq(stringContract.charAt(testStr, 0), bytes2(0x6800), "h = 0x6800");
        assertEq(stringContract.charAt(testStr, 1), bytes2(0x6500), "e = 0x6500");
        assertEq(stringContract.charAt(testStr, 2), bytes2(0x6c00), "l = 0x6c00");
        assertEq(stringContract.charAt(testStr, 3), bytes2(0x6c00), "l = 0x6c00");
        assertEq(stringContract.charAt(testStr, 4), bytes2(0x6f00), "o = 0x6f00");
    }
    
    function test_CharAt_EdgeCases() public {
        // Test boundary at exact length
        bytes2 result = stringContract.charAt("test", 4);
        assertEq(result, bytes2(0x0000), "Index at length should return 0x0000");
        
        // Test very large index (simulating negative)
        result = stringContract.charAt("test", type(uint256).max);
        assertEq(result, bytes2(0x0000), "Max uint should return 0x0000");
    }
    
    // ============ Fuzz Testing ============
    
    function testFuzz_CountBitSetAsm(uint8 data) public {
        uint8 asmResult = bitwise.countBitSetAsm(data);
        uint8 refResult = bitwise.countBitSet(data);
        assertEq(asmResult, refResult, "Assembly should match reference for all inputs");
    }
    
    function testFuzz_CharAt(string memory input, uint256 index) public {
        bytes2 result = stringContract.charAt(input, index);
        
        // If index >= length, should return 0x0000
        if (bytes(input).length == 0 || index >= bytes(input).length) {
            assertEq(result, bytes2(0x0000), "Should return 0x0000 for invalid index");
        } else {
            // Should return non-zero for valid index
            assertTrue(result != bytes2(0x0000), "Should return character for valid index");
        }
    }
}