// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Script, console} from "forge-std/Script.sol";
import {AbyDevNFT} from "../src/AbyDevNFT.sol";

contract AbyDevNFTScript is Script {
    function run() public {
        vm.startBroadcast();

        AbyDevNFT nft = new AbyDevNFT();
        console.log("AbyDevNFT deployed at:", address(nft));

        vm.stopBroadcast();
    }
}