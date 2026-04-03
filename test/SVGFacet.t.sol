// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "../contracts/Diamond.sol";
import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/SVGFacet.sol";
import "./helpers/DiamondUpgradeHelper.sol";
import "forge-std/console2.sol";


contract SVGFacetTest is DiamondUpgradeHelper {
    Diamond internal diamond;
    SVGFacet internal svg;

    function setUp() public {
        DiamondCutFacet dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));

        SVGFacet svgFacet = new SVGFacet();

        address[] memory addAddrs = new address[](1);
        addAddrs[0] = address(svgFacet);

        string[] memory names = new string[](1);
        names[0] = "SVGFacet";

        IDiamondCut.FacetCut[] memory cuts = buildAddCutsByNames(addAddrs, names);
        executeDiamondCut(IDiamondCut(address(diamond)), cuts, address(0), "");

        svg = SVGFacet(address(diamond));
    }


    function testSetAndGetTokenSVG() public {
        svg.setTokenSVG(1, "PHN2Zz48L3N2Zz4=");
        assertEq(svg.getTokenSVG(1), "PHN2Zz48L3N2Zz4=");
    }

    function testTokenURIReturnsDataUriPrefix() public {
        svg.setTokenSVG(5, "abc123");
        assertEq(svg.tokenURI(5), "data:image/svg+xml;base64,abc123");
    }

    function testPrintCurrentSvg() public {
     svg.setTokenSVG(1, "PHN2Zz48L3N2Zz4="); 

         console2.log("stored tokenSVG:");
         console2.log(svg.getTokenSVG(1));

        console2.log("tokenURI:");
        console2.log(svg.tokenURI(1));
    }

}
