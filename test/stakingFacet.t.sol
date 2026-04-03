// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "../contracts/Diamond.sol";
import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/ERC721Facet.sol";
import "../contracts/facets/StakingFacet.sol";
import "./helpers/DiamondUpgradeHelper.sol";

contract StakingFacetTest is DiamondUpgradeHelper {
    Diamond internal diamond;
    ERC721Facet internal erc721;
    StakingFacet internal staking;

    address internal marvel = address(0xA11CE);
    address internal nursca = address(0xB0B);
    uint256 internal tokenId = 1;

    function setUp() public {
        DiamondCutFacet dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));

        ERC721Facet erc721Facet = new ERC721Facet();
        StakingFacet stakingFacet = new StakingFacet();

        address[] memory addAddrs = new address[](2);
        addAddrs[0] = address(erc721Facet);
        addAddrs[1] = address(stakingFacet);

        string[] memory names = new string[](2);
        names[0] = "ERC721Facet";
        names[1] = "StakingFacet";

        IDiamondCut.FacetCut[] memory cuts = buildAddCutsByNames(addAddrs, names);
        executeDiamondCut(IDiamondCut(address(diamond)), cuts, address(0), "");

        erc721 = ERC721Facet(address(diamond));
        staking = StakingFacet(address(diamond));

        erc721.mint(marvel, tokenId);
    }

    function testStakeSetsStakerAndTimestamp() public {
        vm.prank(marvel);
        staking.stake(tokenId);

        assertEq(staking.getStaker(tokenId), marvel);
        assertEq(staking.getStakedAt(tokenId), block.timestamp);
    }

    function testNonOwnerCanStake() public {
        vm.prank(nursca);
        staking.stake(tokenId);

        assertEq(staking.getStaker(tokenId), nursca);
        assertEq(staking.getStakedAt(tokenId), block.timestamp);
    }

    function testStakeRevertsWhenAlreadyStaked() public {
        vm.prank(marvel);
        staking.stake(tokenId);

        vm.prank(nursca);
        vm.expectRevert("Already staked");
        staking.stake(tokenId);
    }

    function testUnstakeClearsState() public {
        vm.prank(marvel);
        staking.stake(tokenId);

        vm.warp(block.timestamp + 10);
        vm.prank(nursca);
        staking.unstake(tokenId);

        assertEq(staking.getStaker(tokenId), address(0));
        assertEq(staking.getStakedAt(tokenId), 0);
    }

    function testStakeRevertsForNonexistentToken() public {
        vm.prank(nursca);
        vm.expectRevert("Token does not exist");
        staking.stake(999);
    }
}
