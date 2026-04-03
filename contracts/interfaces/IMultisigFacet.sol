// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { IDiamondCut } from "./IDiamondCut.sol";

interface IMultisigFacet {
    function proposeUpgrade(IDiamondCut.FacetCut[] memory diamondCut, address init, bytes memory initCalldata) external returns (uint256);
    function approveProposal(uint256 proposalId) external;
    function executeProposal(uint256 proposalId, IDiamondCut.FacetCut[] memory diamondCut, address init, bytes memory initCalldata) external;
    function getProposal(uint256 proposalId) external view returns (uint256 votesFor, uint256 votesAgainst, address proposer);
}