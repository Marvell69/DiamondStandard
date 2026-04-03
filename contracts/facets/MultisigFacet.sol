
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import { AppStorage } from "../AppStorage.sol";
import { IDiamondCut } from "../interfaces/IDiamondCut.sol";

contract MultisigFacet {
    AppStorage internal s;

    event ProposalCreated(uint256 indexed proposalId, address proposer, string description);
    event ProposalApproved(uint256 indexed proposalId, address approver);
    event ProposalExecuted(uint256 indexed proposalId);

    function proposeUpgrade(IDiamondCut.FacetCut[] memory diamondCut, address init, bytes memory initCalldata) external returns (uint256) {
        require(s.isMultisigMember[msg.sender], "Not a multisig member");
        uint256 proposalId = s.nextProposalId++;
        s.proposals[proposalId].id = proposalId;
        s.proposals[proposalId].proposer = msg.sender;
        s.proposals[proposalId].description = "Diamond upgrade";
        s.proposals[proposalId].proposalHash = keccak256(abi.encode(diamondCut, init, initCalldata));
        emit ProposalCreated(proposalId, msg.sender, s.proposals[proposalId].description);
        return proposalId;
    }

    function approveProposal(uint256 proposalId) external {
        require(s.isMultisigMember[msg.sender], "Not a multisig member");
        require(s.proposals[proposalId].proposer != address(0), "Proposal not found");
        require(!s.proposals[proposalId].executed, "Already executed");
        require(!s.proposals[proposalId].hasVoted[msg.sender], "Already voted");
        s.proposals[proposalId].hasVoted[msg.sender] = true;
        s.proposals[proposalId].votesFor++;
        emit ProposalApproved(proposalId, msg.sender);
    }

    function executeProposal(uint256 proposalId, IDiamondCut.FacetCut[] memory diamondCut, address init, bytes memory initCalldata) external {
        require(s.isMultisigMember[msg.sender], "Not a multisig member");
        require(s.proposals[proposalId].proposer != address(0), "Proposal not found");
        require(!s.proposals[proposalId].executed, "Already executed");
        require(s.proposals[proposalId].votesFor >= s.multisigThreshold, "Not enough votes");
        
        s.proposals[proposalId].executed = true;
        IDiamondCut(address(this)).diamondCut(diamondCut, init, initCalldata);
        emit ProposalExecuted(proposalId);
    }

    function getProposal(uint256 proposalId) external view returns (uint256 votesFor, uint256 votesAgainst, address proposer) {
        return (s.proposals[proposalId].votesFor, s.proposals[proposalId].votesAgainst, s.proposals[proposalId].proposer);
    }
}
