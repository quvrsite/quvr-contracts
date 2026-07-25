// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

import {Script} from "forge-std/Script.sol";
import {QuiverReferralRegistry} from "../src/QuiverReferralRegistry.sol";

/// @dev Usage:
///   forge script script/Deploy.s.sol:Deploy \
///     --rpc-url $ROBINHOOD_CHAIN_RPC_URL \
///     --private-key $DEPLOYER_PRIVATE_KEY \
///     --broadcast --verify
contract Deploy is Script {
    function run() external {
        address pointsWriter = vm.envAddress("POINTS_WRITER_ADDRESS");
        vm.startBroadcast();
        new QuiverReferralRegistry(pointsWriter);
        vm.stopBroadcast();
    }
}
