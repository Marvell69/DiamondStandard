// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { AppStorage } from "../AppStorage.sol";

contract SVGFacet {
    AppStorage internal s;

    function setTokenSVG(uint256 tokenId, string calldata svg) external {
        s.tokenSVGs[tokenId] = svg;
    }

    function getTokenSVG(uint256 tokenId) external view returns (string memory) {
        return s.tokenSVGs[tokenId];
    }

    function tokenURI(uint256 tokenId) external view returns (string memory) {
    
        return string(abi.encodePacked("data:image/svg+xml;base64,", s.tokenSVGs[tokenId]));
    }
}