// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title AccessControlFlaw
/// @notice Intentionally vulnerable contract for security research.
contract AccessControlFlaw {
    address public owner;
    uint256 public treasury;

    constructor() {
        owner = msg.sender;
    }

    function deposit() external payable {
        treasury += msg.value;
    }

    // VULNERABLE: anyone can overwrite owner
    function setOwner(address newOwner) external {
        require(newOwner != address(0), "Zero address");
        owner = newOwner;
    }

    // VULNERABLE: anyone can drain funds
    function withdrawAll(address payable to) external {
        uint256 amount = treasury;
        treasury = 0;
        (bool success, ) = to.call{value: amount}("");
        require(success, "Transfer failed");
    }
}
