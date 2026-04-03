// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/DiamondLoupeFacet.sol";
import "../contracts/facets/OwnershipFacet.sol";
import "../contracts/facets/ERC721Facet.sol";
import "../contracts/Diamond.sol";

import "./helpers/DiamondUpgradeHelper.sol";

contract DiamondDeployer is DiamondUpgradeHelper {
    //contract types of facets to be deployed
    Diamond diamond;
    DiamondCutFacet dCutFacet;
    DiamondLoupeFacet dLoupe;
    OwnershipFacet ownerF;
    ERC721Facet erc721;

    function testDeployDiamondAndUpgradeERC721() public {
        // deploy diamond facets
        dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));
        dLoupe = new DiamondLoupeFacet();
        ownerF = new OwnershipFacet();
            
            
        address[] memory addAddrs = new address[](3);
        addAddrs[0] = address(dLoupe);
        addAddrs[1] = address(ownerF);

        // this adds the NFT facet to the diamond
        erc721 = new ERC721Facet();
        addAddrs[2] = address(erc721);

        string[] memory names = new string[](3);
        names[0] = "DiamondLoupeFacet";
        names[1] = "OwnershipFacet";
        names[2] = "ERC721Facet";

            // 
        IDiamondCut.FacetCut[] memory cuts = buildAddCutsByNames(
            addAddrs,
            names
        );

        // this executes the diamond cut upgrade and adds the facetbto the diamond
        executeDiamondCut(IDiamondCut(address(diamond)), cuts, address(0), "");

        // verify ERC721 facet and sets the name and symbol
        ERC721Facet(address(diamond)).setName("SkyNFt");
        ERC721Facet(address(diamond)).setSymbol("SNFT");
        assertEq(ERC721Facet(address(diamond)).name(), "SkyNFt");
        assertEq(ERC721Facet(address(diamond)).symbol(), "SNFT");

        // this mints the token to the address
        ERC721Facet(address(diamond)).mint(address(0x1), 1);

        // this checke the owner of the token
        assertEq(ERC721Facet(address(diamond)).ownerOf(1), address(0x1));

        // this checks the balance
        assertEq(ERC721Facet(address(diamond)).balanceOf(address(0x1)), 1);

        // upgrade using a new facet implementation (same selector set)
        //  and it shows that the data is still preserved after the upgrade
        ERC721Facet erc721V2 = new ERC721Facet();

        IDiamondCut.FacetCut[] memory replaceCuts = new IDiamondCut.FacetCut[](1);
        replaceCuts[0] = buildReplaceCutByName(
            DiamondLoupeFacet(address(diamond)),
            address(erc721V2),
            "ERC721Facet"
        );

        executeDiamondCut(IDiamondCut(address(diamond)), replaceCuts, address(0), "");

        // this confirms that the previous data still remains the samee after the upgrade
        assertEq(ERC721Facet(address(diamond)).ownerOf(1), address(0x1));
        assertEq(ERC721Facet(address(diamond)).balanceOf(address(0x1)), 1);
    }

    function testMintFunction() public {
        // this deploys the diamond facets

        dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));
        dLoupe = new DiamondLoupeFacet();
        ownerF = new OwnershipFacet();

        address[] memory addAddrs = new address[](3);
        addAddrs[0] = address(dLoupe);
        addAddrs[1] = address(ownerF);

        erc721 = new ERC721Facet();
        addAddrs[2] = address(erc721);

        string[] memory names = new string[](3);
        names[0] = "DiamondLoupeFacet";
        names[1] = "OwnershipFacet";
        names[2] = "ERC721Facet";

        IDiamondCut.FacetCut[] memory cuts = buildAddCutsByNames(
            addAddrs,
            names
        );
        executeDiamondCut(IDiamondCut(address(diamond)), cuts, address(0), "");

        // Test 1: Successful mint to valid address
        address tokenOwner = address(0xABCD);
        uint256 tokenId = 101;
        ERC721Facet(address(diamond)).mint(tokenOwner, tokenId);
        
        assertEq(ERC721Facet(address(diamond)).ownerOf(tokenId), tokenOwner);
        assertEq(ERC721Facet(address(diamond)).balanceOf(tokenOwner), 1);

        // Test 2: Mint multiple tokens to same owner
        uint256 tokenId2 = 102;
        ERC721Facet(address(diamond)).mint(tokenOwner, tokenId2);
        assertEq(ERC721Facet(address(diamond)).ownerOf(tokenId2), tokenOwner);
        assertEq(ERC721Facet(address(diamond)).balanceOf(tokenOwner), 2);

        // Test 3: Mint to different owner
        address tokenOwner2 = address(0xDEF0);
        uint256 tokenId3 = 103;
        ERC721Facet(address(diamond)).mint(tokenOwner2, tokenId3);
        assertEq(ERC721Facet(address(diamond)).ownerOf(tokenId3), tokenOwner2);
        assertEq(ERC721Facet(address(diamond)).balanceOf(tokenOwner2), 1);

        // Test 4: Mint to zero address should revert
        vm.expectRevert("ERC721: mint to zero address");
        ERC721Facet(address(diamond)).mint(address(0), 104);

        // Test 5: Double mint should revert
        vm.expectRevert("ERC721: token already minted");
        ERC721Facet(address(diamond)).mint(tokenOwner, tokenId);
    }
}
