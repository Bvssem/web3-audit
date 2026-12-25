// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title DelegatecallProxy
/// @notice Intentionally vulnerable contract for security research.
contract DelegatecallProxy {
    address public owner;
    uint256 public value;

    constructor() {
        owner = msg.sender;
    }

    function setValue(uint256 newValue) external {
        value = newValue;
    }

    // VULNERABLE: arbitrary delegatecall in this storage context
    function execute(address target, bytes calldata data) external {
        (bool success, ) = target.delegatecall(data);
        require(success, "Delegatecall failed");
    }
}
