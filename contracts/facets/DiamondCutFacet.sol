// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/******************************************************************************\
* Author: Nick Mudge <nick@perfectabstractions.com> (https://twitter.com/mudgen)
* EIP-2535 Diamonds: https://eips.ethereum.org/EIPS/eip-2535
/******************************************************************************/

import { IDiamondCut } from "../interfaces/IDiamondCut.sol";
import { LibDiamond } from "../libraries/LibDiamond.sol";
import { AppStorage } from "../AppStorage.sol";

contract DiamondCutFacet is IDiamondCut {
    AppStorage internal s;

    /// @notice Add/replace/remove any number of functions and optionally execute
    ///         a function with delegatecall
    /// @param _diamondCut Contains the facet addresses and function selectors
    /// @param _init The address of the contract or facet to execute _calldata
    /// @param _calldata A function call, including function selector and arguments
    ///                  _calldata is executed with delegatecall on _init
    function diamondCut(
        FacetCut[] calldata _diamondCut,
        address _init,
        bytes calldata _calldata
    ) external override {
        // Bootstrap: before multisig is initialized (threshold == 0), contract owner can cut.
        // After initialization, only internal self-calls are allowed (via MultisigFacet flow).
        if (s.multisigThreshold == 0) {
            LibDiamond.enforceIsContractOwner();
        } else {
            require(msg.sender == address(this), "Only multisig");
        }
        LibDiamond.diamondCut(_diamondCut, _init, _calldata);
    }
}
