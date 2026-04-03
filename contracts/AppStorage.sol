// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

struct Proposal {
    uint256 id;
    address proposer;
    string description;
    uint256 votesFor;
    uint256 votesAgainst;
    bytes32 proposalHash;
    bool executed;
    mapping(address => bool) hasVoted;
}

struct AppStorage {

    // ERC721
    string name;
    string symbol;

    mapping(uint256 => address) owners;
    mapping(address => uint256) balances;
    
       // function getStorage() internal pure returns (AppStorage storage s) {
    //     assembly {
    //         s.slot := 0
    //     }



    // ERC20
    string erc20Name;
    string erc20Symbol;
    uint8 erc20Decimals;
    uint256 erc20TotalSupply;
    mapping(address=> uint256)erc20Balances;
    mapping(address =>mapping(address => uint256)) erc20Allowances;
    

    // Staking
    mapping(uint256 => address) staker;
    mapping(uint256 => uint256) stakedAt;

    // Borrower
    mapping(uint256 => address) borrower;
    mapping(uint256 => uint256) borrowedAt;

    // Marketplace
    mapping(uint256 => uint256) listingPrice;
    mapping(uint256 => address) listed;

    //Multisig
    address[] multisigMembers;
    uint256 multisigThreshold;
    mapping(address => bool) isMultisigMember;
    
    mapping(uint256 => Proposal) proposals;
    uint256 nextProposalId;

    // SVG
    mapping(uint256 => string) tokenSVGs;


 
}


