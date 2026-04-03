// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { AppStorage } from "../AppStorage.sol";
contract ERC721Facet {
    AppStorage internal s;

    function setName(string memory _name) external {
        s.name = _name;
    }

    function name() external view returns (string memory) {
        return s.name;
    }

    function setSymbol(string memory _symbol) external {
        s.symbol = _symbol;
    }

    function symbol() external view returns (string memory) {
        return s.symbol;
    }
 
  function transferFrom(address from, address to, uint256 tokenId) external {
    //  
    }

    function transfer(address to, uint256 tokenId) external {
        // 
    }
    function mint(address to, uint256 tokenId) external {
        require(to != address(0), "ERC721: mint to zero address");
        require(s.owners[tokenId] == address(0), "ERC721: token already minted");

        s.owners[tokenId] = to;
        s.balances[to] += 1;
    }

    function ownerOf(uint256 tokenId) external view returns (address) {
        address owner = s.owners[tokenId];
        require(owner != address(0), "ERC721: owner query for nonexistent token");
        return owner;
    }

    function balanceOf(address owner) external view returns (uint256) {
        require(owner != address(0), "ERC721: balance query for zero address");
        return s.balances[owner];
    }
}
