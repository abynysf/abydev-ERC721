// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {AbyDevNFT} from "../src/AbyDevNFT.sol";

contract AbyDevNFTTest is Test {
    AbyDevNFT public nft;
    address public owner;
    address public user1;

    function setUp() public {
        owner = makeAddr("owner");
        user1 = makeAddr("user1");
        vm.prank(owner);
        nft = new AbyDevNFT();
    }

    function test_name() public view {
        assertEq(nft.name(), "AbyDevNFT");
        assertEq(nft.symbol(), "ABNFT");
    }

    function test_mint() public {
        vm.deal(user1, 1 ether);
        vm.prank(user1);
        nft.mint{value: 0.01 ether}();

        assertEq(nft.ownerOf(0), user1);
        assertEq(nft.balanceOf(user1), 1);
        assertEq(nft.totalMinted(), 1);
    }

    function test_mintInsufficientETH() public {
        vm.deal(user1, 1 ether);
        vm.prank(user1);
        vm.expectRevert(AbyDevNFT.InsufficientPayment.selector);
        nft.mint{value: 0.001 ether}();
    }

    function test_mintSoldOut() public {
        // Mint all 128
        for (uint256 i = 0; i < 128; i++) {
            address minter = makeAddr(string(abi.encodePacked("minter", i)));
            vm.deal(minter, 0.01 ether);
            vm.prank(minter);
            nft.mint{value: 0.01 ether}();
        }

        // 101st should fail
        vm.deal(user1, 0.01 ether);
        vm.prank(user1);
        vm.expectRevert(AbyDevNFT.SoldOut.selector);
        nft.mint{value: 0.01 ether}();
    }

    function test_withdraw() public {
        // Mint to add ETH to contract
        vm.deal(user1, 0.01 ether);
        vm.prank(user1);
        nft.mint{value: 0.01 ether}();

        uint256 balanceBefore = owner.balance;
        vm.prank(owner);
        nft.withdraw();
        assertEq(owner.balance - balanceBefore, 0.01 ether);
    }

    function test_withdrawNotOwner() public {
        vm.prank(user1);
        vm.expectRevert();
        nft.withdraw();
    }
}
