// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { AppStorage } from "../AppStorage.sol";

contract ERC721BorrowerFacet {
    AppStorage internal s;

    event Borrowed(uint256 indexed tokenId, address indexed borrower);
    event Returned(uint256 indexed tokenId, address indexed borrower);

    function borrow(uint256 tokenId) external {
        require(s.owners[tokenId] == msg.sender, "Not owner");
        require(s.borrower[tokenId] == address(0), "Already borrowed");
        s.borrower[tokenId] = msg.sender;
        s.borrowedAt[tokenId] = block.timestamp;
        emit Borrowed(tokenId, msg.sender);
    }

    function returnBorrow(uint256 tokenId) external {
        require(s.borrower[tokenId] == msg.sender, "Not borrower");
        delete s.borrower[tokenId];
        delete s.borrowedAt[tokenId];
        emit Returned(tokenId, msg.sender);
    }

    function getBorrower(uint256 tokenId) external view returns (address) {
        return s.borrower[tokenId];
    }

    function getBorrowedAt(uint256 tokenId) external view returns (uint256) {
        return s.borrowedAt[tokenId];
    }
}
