// SPDX-License-Identifier: MIT

pragma solidity ^0.8.4;

contract BitWise {
    // count the number of bit set in data.  i.e. data = 7, result = 3
    function countBitSet(uint8 data) public pure returns (uint8 result) {
        for( uint i = 0; i < 8; i += 1) {
            if( ((data >> i) & 1) == 1) {
                result += 1;
            }
        }
    }

    function countBitSetAsm(uint8 data ) public pure returns (uint8 result) {
        assembly {
            // Initialize result to 0
            result := 0
            
            // Loop through each bit position (0 to 7)
            for { let i := 0 } lt(i, 8) { i := add(i, 1) } {
                // Shift data right by i positions, AND with 1 to get the bit value
                // Add the bit value to result
                result := add(result, and(shr(i, data), 1))
            }
        }
    }
}

// Add following test cases for String contract: 
// charAt("abcdef", 2) should return 0x6300
// charAt("", 0) should return 0x0000
// charAt("george", 10) should return 0x0000

contract String {
   function charAt(string memory input, uint index) public pure returns(bytes2) {
        assembly{
            // add logic here
            // return the character from input at the given 
            // index
            // where index is base 0
            
            // Load string length
            let len := mload(input)
            
            // Initialize result  
            let res := 0
            
            // Only process if index < length
            if lt(index, len) {
                // Get pointer to string data
                let data := add(input, 0x20)
                
                // Calculate memory location of the character
                // For index < 32, it's in the first word
                // For index >= 32, need to calculate offset
                let charLocation := add(data, index)
                
                // Load byte at that location
                let char := byte(0, mload(charLocation))
                
                // Shift left 8 bits to make bytes2
                res := shl(8, char)
            }
            
            // Stores and returns
            // For bytes2, ABI encoding expects left-aligned value
            // Shift our result left by 240 bits (30 bytes) to left-align it
            let leftAligned := shl(240, res)
            mstore(0x00, leftAligned)
            return(0x00, 0x20)
        }
   }
}