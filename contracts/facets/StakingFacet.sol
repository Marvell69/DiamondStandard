// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { AppStorage } from "../AppStorage.sol";

contract StakingFacet {
    AppStorage internal s;

    event Staked(uint256 indexed tokenId, address indexed staker);
    event Unstaked(uint256 indexed tokenId, address indexed staker);

    function stake(uint256 tokenId) external {
        require(s.owners[tokenId] != address(0), "Token does not exist");
        require(s.staker[tokenId] == address(0), "Already staked");
        s.staker[tokenId] = msg.sender;
        s.stakedAt[tokenId] = block.timestamp;
        emit Staked(tokenId, msg.sender);
    }

    function unstake(uint256 tokenId) external {
        require(s.staker[tokenId] == msg.sender, "Not staker");
        delete s.staker[tokenId];
        delete s.stakedAt[tokenId];
        emit Unstaked(tokenId, msg.sender);
    }

    function getStaker(uint256 tokenId) external view returns (address) {
        return s.staker[tokenId];
    }

    function getStakedAt(uint256 tokenId) external view returns (uint256) {
        return s.stakedAt[tokenId];
    }
}
