// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { AppStorage } from "../AppStorage.sol";

contract MarketplaceFacet {
    AppStorage internal s;

    event Listed(uint256 indexed tokenId, uint256 price, address seller);
    event Bought(uint256 indexed tokenId, uint256 price, address buyer, address seller);
    event Unlisted(uint256 indexed tokenId);

    function list(uint256 tokenId, uint256 price) external {
        require(s.owners[tokenId] == msg.sender, "Not owner");
        require(price > 0, "Price must be > 0");
        s.listingPrice[tokenId] = price;
        s.listed[tokenId] = msg.sender;
        emit Listed(tokenId, price, msg.sender);
    }

    function unlist(uint256 tokenId) external {
        require(s.listed[tokenId] == msg.sender, "Not lister");
        delete s.listingPrice[tokenId];
        delete s.listed[tokenId];
        emit Unlisted(tokenId);
    }

    function buy(uint256 tokenId) external {
        uint256 price = s.listingPrice[tokenId];
        require(price > 0, "Not listed");
        address seller = s.listed[tokenId];
        require(s.erc20Balances[msg.sender] >= price, "Insufficient ERC20 balance");

        // Transfers ERC20
        s.erc20Balances[msg.sender] -= price;
        s.erc20Balances[seller] += price;

        // Transfers NFT
        s.owners[tokenId] = msg.sender;
        s.balances[seller] -= 1;
        s.balances[msg.sender] += 1;

        delete s.listingPrice[tokenId];
        delete s.listed[tokenId];

        emit Bought(tokenId, price, msg.sender, seller);
    }

    function getListing(uint256 tokenId) external view returns (uint256 price, address seller) {
        return (s.listingPrice[tokenId], s.listed[tokenId]);
    }
}