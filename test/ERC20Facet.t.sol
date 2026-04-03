// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "../contracts/Diamond.sol";
import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/ERC20Facet.sol";
import "../contracts/upgradeInitializers/DiamondInit.sol";
import "./helpers/DiamondUpgradeHelper.sol";

contract ERC20FacetTest is DiamondUpgradeHelper {
    Diamond internal diamond;
    ERC20Facet internal erc20;

    function setUp() public {
        DiamondCutFacet dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));

        ERC20Facet erc20Facet = new ERC20Facet();
        DiamondInit init = new DiamondInit();

        address[] memory addAddrs = new address[](1);
        addAddrs[0] = address(erc20Facet);

        string[] memory names = new string[](1);
        names[0] = "ERC20Facet";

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
                "SnowToken",
                "SNT",
                18
            )
        );

        erc20 = ERC20Facet(address(diamond));
    }

    function testMetadataAndInitialSupply() public {
        assertEq(erc20.erc20Name(), "SnowToken");
        assertEq(erc20.erc20Symbol(), "SNT");
        assertEq(erc20.erc20Decimals(), 18);
        assertEq(erc20.erc20TotalSupply(), 1_000_000 * 10 ** 18);
        assertEq(erc20.erc20BalanceOf(address(this)), 1_000_000 * 10 ** 18);
    }

    function testTransfer() public {
        address receiver = address(0xBEEF);
        uint256 amount = 1_000 ether;

        assertTrue(erc20.erc20Transfer(receiver, amount));
        assertEq(erc20.erc20BalanceOf(receiver), amount);
        assertEq(erc20.erc20BalanceOf(address(this)), (1_000_000 * 10 ** 18) - amount);
    }

    function testApproveAndTransferFrom() public {
        address spender = address(0xCAFE);
        address receiver = address(0xBEEF);
        uint256 allowanceAmount = 500 ether;
        uint256 transferAmount = 200 ether;

        assertTrue(erc20.erc20Approve(spender, allowanceAmount));
        assertEq(erc20.erc20Allowance(address(this), spender), allowanceAmount);

        vm.prank(spender);
        assertTrue(erc20.erc20TransferFrom(address(this), receiver, transferAmount));

        assertEq(erc20.erc20BalanceOf(receiver), transferAmount);
        assertEq(erc20.erc20Allowance(address(this), spender), allowanceAmount - transferAmount);
    }

    function testTransferRevertsOnInsufficientBalance() public {
        vm.prank(address(0xDEAD));
        vm.expectRevert("Insufficient balance");
        erc20.erc20Transfer(address(0xBEEF), 1);
    }
}
