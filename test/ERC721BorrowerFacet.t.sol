// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "../contracts/Diamond.sol";
import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/ERC721Facet.sol";
import "../contracts/facets/ERC721BorrowerFacet.sol";
import "./helpers/DiamondUpgradeHelper.sol";

contract ERC721BorrowerFacetTest is DiamondUpgradeHelper {
    Diamond internal diamond;
    ERC721Facet internal erc721;
    ERC721BorrowerFacet internal borrowerFacet;

    address internal marvel = address(0xA11CE);
    address internal nursca = address(0xB0B);
    uint256 internal tokenId = 1;

    function setUp() public {
        DiamondCutFacet dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));

        ERC721Facet erc721Facet = new ERC721Facet();
        ERC721BorrowerFacet bFacet = new ERC721BorrowerFacet();

        address[] memory addAddrs = new address[](2);
        addAddrs[0] = address(erc721Facet);
        addAddrs[1] = address(bFacet);

        string[] memory names = new string[](2);
        names[0] = "ERC721Facet";
        names[1] = "ERC721BorrowerFacet";

        IDiamondCut.FacetCut[] memory cuts = buildAddCutsByNames(addAddrs, names);
        executeDiamondCut(IDiamondCut(address(diamond)), cuts, address(0), "");

        erc721 = ERC721Facet(address(diamond));
        borrowerFacet = ERC721BorrowerFacet(address(diamond));

        erc721.mint(marvel, tokenId);
    }

    function testBorrowSetsBorrowerAndTimestamp() public {
        vm.prank(marvel);
        borrowerFacet.borrow(tokenId);

        assertEq(borrowerFacet.getBorrower(tokenId), marvel);
        assertEq(borrowerFacet.getBorrowedAt(tokenId), block.timestamp);
    }

    function testBorrowRevertsForNonOwner() public {
        vm.prank(nursca);
        vm.expectRevert("Not owner");
        borrowerFacet.borrow(tokenId);
    }


    function testBorrowRevertsWhenAlreadyBorrowed() public {
        vm.prank(marvel);
        borrowerFacet.borrow(tokenId);

        vm.prank(marvel);
        vm.expectRevert("Already borrowed");
        borrowerFacet.borrow(tokenId);
    }

    function testBorrowRevertsForNonexistentToken() public {
        vm.prank(nursca);
        vm.expectRevert("Not owner");
        borrowerFacet.borrow(999);
    }
}
