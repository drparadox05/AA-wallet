// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.30;

import {Script, console} from "forge-std/Script.sol";
import {MinimalAccount} from "../src/ethereum/MinimalAccount.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployMinimal is Script {
    function run() external {}

    function deployMinimal() public returns (HelperConfig, MinimalAccount) {
        HelperConfig helperConfig = new HelperConfig();
        HelperConfig.NetworkConfig memory networkConfig = helperConfig
            .getNetworkConfig();

        vm.startBroadcast(networkConfig.account);
        MinimalAccount minimalAccount = new MinimalAccount(
            networkConfig.entryPoint
        );
        minimalAccount.transferOwnership(networkConfig.account);
        vm.stopBroadcast();

        console.log("MinimalAccount deployed at:", address(minimalAccount));

        return (helperConfig, minimalAccount);
    }
}
