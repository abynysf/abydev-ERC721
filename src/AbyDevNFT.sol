// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

/// @title AbyDevNFT
/// @notice A simple ERC721 collection with a fixed supply and public mint.
contract AbyDevNFT is ERC721, Ownable, ReentrancyGuard {
    error SoldOut();
    error InsufficientPayment();
    error WithdrawFailed();

    event Withdrawn(address indexed to, uint256 amount);

    uint256 private _nextTokenId;
    uint256 public constant MAX_SUPPLY = 128;
    uint256 public constant MINT_PRICE = 0.01 ether;

    constructor() ERC721("AbyDevNFT", "ABNFT") Ownable(msg.sender) {}

    /// @notice Mint a single NFT. Requires exactly MINT_PRICE in ETH.
    function mint() external payable {
        if (_nextTokenId >= MAX_SUPPLY) revert SoldOut();
        if (msg.value < MINT_PRICE) revert InsufficientPayment();

        _mint(msg.sender, _nextTokenId);

        unchecked {
            _nextTokenId++;
        }
    }

    /// @notice Withdraw all contract ETH to the owner.
    function withdraw() external onlyOwner nonReentrant {
        uint256 balance = address(this).balance;
        (bool success,) = payable(owner()).call{value: balance}("");
        if (!success) revert WithdrawFailed();

        emit Withdrawn(owner(), balance);
    }

    /// @notice Returns the total number of tokens minted so far.
    function totalMinted() external view returns (uint256) {
        return _nextTokenId;
    }
}
