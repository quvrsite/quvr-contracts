// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Test} from "forge-std/Test.sol";
import {QuiverReferralRegistry} from "../src/QuiverReferralRegistry.sol";

contract QuiverReferralRegistryTest is Test {
    QuiverReferralRegistry registry;
    address owner = address(this);
    address writer = address(0xBEEF);
    address alice = address(0xA11CE);
    address bob = address(0xB0B);

    function setUp() public {
        registry = new QuiverReferralRegistry(writer);
    }

    function test_RegisterReferral() public {
        vm.prank(alice);
        registry.registerReferral(bob);
        assertEq(registry.referrerOf(alice), bob);
    }

    function test_RevertOnSelfReferral() public {
        vm.prank(alice);
        vm.expectRevert(QuiverReferralRegistry.SelfReferral.selector);
        registry.registerReferral(alice);
    }

    function test_RevertOnDoubleReferral() public {
        vm.startPrank(alice);
        registry.registerReferral(bob);
        vm.expectRevert(QuiverReferralRegistry.AlreadyReferred.selector);
        registry.registerReferral(address(0xC0FFEE));
        vm.stopPrank();
    }

    function test_OnlyWriterCanGrantPoints() public {
        vm.prank(alice);
        vm.expectRevert(QuiverReferralRegistry.NotPointsWriter.selector);
        registry.grantPoints(alice, 100, "bridge_completed");
    }

    function test_GrantPoints() public {
        vm.prank(writer);
        registry.grantPoints(alice, 100, "bridge_completed");
        assertEq(registry.points(alice), 100);
    }

    function test_OnlyOwnerCanChangeWriter() public {
        vm.prank(alice);
        vm.expectRevert(QuiverReferralRegistry.NotOwner.selector);
        registry.setPointsWriter(alice);
    }
}
