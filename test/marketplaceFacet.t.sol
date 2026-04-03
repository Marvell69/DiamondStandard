// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "../contracts/Diamond.sol";
import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/ERC721Facet.sol";
import "../contracts/facets/ERC20Facet.sol";
import "../contracts/facets/MarketplaceFacet.sol";
import "../contracts/upgradeInitializers/DiamondInit.sol";
import "./helpers/DiamondUpgradeHelper.sol";

contract MarketplaceFacetTest is DiamondUpgradeHelper {
    Diamond internal diamond;
    ERC721Facet internal erc721;
    ERC20Facet internal erc20;
    MarketplaceFacet internal marketplace;

    address internal seller = address(0xAAAA);
    address internal buyer = address(0xBBBB);
    uint256 internal tokenId = 1;
    uint256 internal price = 100;

    function setUp() public {
        DiamondCutFacet dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));

        ERC721Facet erc721Facet = new ERC721Facet();
        ERC20Facet erc20Facet = new ERC20Facet();
        MarketplaceFacet marketFacet = new MarketplaceFacet();

        DiamondInit init = new DiamondInit();

        address[] memory addAddrs = new address[](3);
        addAddrs[0] = address(erc20Facet);
        addAddrs[1] = address(erc721Facet);
        addAddrs[2] = address(marketFacet);

        string[] memory names = new string[](3);
        names[0] = "ERC20Facet";
        names[1] = "ERC721Facet";
        names[2] = "MarketplaceFacet";

        IDiamondCut.FacetCut[] memory cuts = buildAddCutsByNames(addAddrs, names);

        address[] memory members = new address[](1);
        members[0] = address(this);

        executeDiamondCut(
            IDiamondCut(address(diamond)),
            cuts,
            address(init),
            abi.encodeWithSelector(
                DiamondInit.init.selector,
                members,
                1,
                "DiamondToken",
                "DMD",
                18
            )
        );

        erc721 = ERC721Facet(address(diamond));
        erc20 = ERC20Facet(address(diamond));
        marketplace = MarketplaceFacet(address(diamond));

        erc721.mint(seller, tokenId);
        erc20.erc20Transfer(buyer, 1_000);
    }

    function testListStoresListingDetails() public {
        vm.prank(seller);
        marketplace.list(tokenId, price);

        (uint256 listedPrice, address listedSeller) = marketplace.getListing(tokenId);
        assertEq(listedPrice, price);
        assertEq(listedSeller, seller);
    }

    function testListRevertsForNonOwner() public {
        vm.prank(buyer);
        vm.expectRevert("Not owner");
        marketplace.list(tokenId, price);
    }

    function testBuyTransfersNftAndPayment() public {
        vm.prank(seller);
        marketplace.list(tokenId, price);

        vm.prank(buyer);
        marketplace.buy(tokenId);

        assertEq(erc721.ownerOf(tokenId), buyer);
        assertEq(erc20.erc20BalanceOf(buyer), 900);
        assertEq(erc20.erc20BalanceOf(seller), price);

        (uint256 listedPrice, address listedSeller) = marketplace.getListing(tokenId);
        assertEq(listedPrice, 0);
        assertEq(listedSeller, address(0));
    }
}
