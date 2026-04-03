// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/******************************************************************************\
* Author: Nick Mudge <nick@perfectabstractions.com> (https://twitter.com/mudgen)
* EIP-2535 Diamonds: https://eips.ethereum.org/EIPS/eip-2535
*
* Implementation of a diamond.
/******************************************************************************/

import {LibDiamond} from "../libraries/LibDiamond.sol";
import { IDiamondLoupe } from "../interfaces/IDiamondLoupe.sol";
import { IDiamondCut } from "../interfaces/IDiamondCut.sol";
import { IERC173 } from "../interfaces/IERC173.sol";
import { IERC165 } from "../interfaces/IERC165.sol";
import { AppStorage } from "../AppStorage.sol";

// It is exapected that this contract is customized if you want to deploy your diamond
// with data from a deployment script. Use the init function to initialize state variables
// of your diamond. Add parameters to the init funciton if you need to.

contract DiamondInit {    

    function init(address[] memory multisigMembers, uint256 threshold, string memory erc20Name, string memory erc20Symbol, uint8 erc20Decimals) external {
        // adding ERC165 data
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        ds.supportedInterfaces[type(IERC165).interfaceId] = true;
        ds.supportedInterfaces[type(IDiamondCut).interfaceId] = true;
        ds.supportedInterfaces[type(IDiamondLoupe).interfaceId] = true;
        ds.supportedInterfaces[type(IERC173).interfaceId] = true;

        // Initialize AppStorage
        AppStorage storage s;
        assembly {
            s.slot := 0
        }
        s.multisigMembers = multisigMembers;
        s.multisigThreshold = threshold;
        for (uint i = 0; i < multisigMembers.length; i++) {
            s.isMultisigMember[multisigMembers[i]] = true;
        }

        // Initialize ERC20
        s.erc20Name = erc20Name;
        s.erc20Symbol = erc20Symbol;
        s.erc20Decimals = erc20Decimals;
        // Mint initial supply to deployer or multisig
        s.erc20TotalSupply = 1000000 * 10**erc20Decimals;
        s.erc20Balances[msg.sender] = s.erc20TotalSupply;
    }


}