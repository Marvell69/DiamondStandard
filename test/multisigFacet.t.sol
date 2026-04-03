// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.0;

import "../contracts/Diamond.sol";
import "../contracts/interfaces/IDiamondCut.sol";
import "../contracts/facets/DiamondCutFacet.sol";
import "../contracts/facets/MultisigFacet.sol";
import "../contracts/facets/SVGFacet.sol";
import "../contracts/upgradeInitializers/DiamondInit.sol";
import "./helpers/DiamondUpgradeHelper.sol";

contract MultisigFacetTest is DiamondUpgradeHelper {
    Diamond internal diamond;
    MultisigFacet internal multisig;

    address internal member1 = address(0x1111);
    address internal member2 = address(0x2222);
    address internal outsider = address(0x9999);

    function setUp() public {
        DiamondCutFacet dCutFacet = new DiamondCutFacet();
        diamond = new Diamond(address(this), address(dCutFacet));

        MultisigFacet multisigFacet = new MultisigFacet();
        DiamondInit init = new DiamondInit();

        address[] memory addAddrs = new address[](1);
        addAddrs[0] = address(multisigFacet);

        string[] memory names = new string[](1);
        names[0] = "MultisigFacet";

        IDiamondCut.FacetCut[] memory cuts = buildAddCutsByNames(addAddrs, names);

        address[] memory members = new address[](2);
        members[0] = member1;
        members[1] = member2;

        executeDiamondCut(
            IDiamondCut(address(diamond)),
            cuts,
            address(init),
            abi.encodeWithSelector(
                DiamondInit.init.selector,
                members,
                2,
                "SnowToken",
                "SNT",
                18
            )
        );

        multisig = MultisigFacet(address(diamond));
    }

    function testProposeUpgradeByMember() public {
        vm.prank(member1);
        uint256 proposalId = multisig.proposeUpgrade(new IDiamondCut.FacetCut[](0), address(0), "");

        (uint256 votesFor, , address proposer) = multisig.getProposal(proposalId);
        assertEq(votesFor, 0);
        assertEq(proposer, member1);
    }

    function testProposeUpgradeRevertsForNonMember() public {
        vm.prank(outsider);
        vm.expectRevert("Not a multisig member");
        multisig.proposeUpgrade(new IDiamondCut.FacetCut[](0), address(0), "");
    }

    function testApproveProposalTracksVoteAndPreventsDoubleVote() public {
        vm.prank(member1);
        uint256 proposalId = multisig.proposeUpgrade(new IDiamondCut.FacetCut[](0), address(0), "");

        vm.prank(member1);
        multisig.approveProposal(proposalId);
        (uint256 votesFor, , ) = multisig.getProposal(proposalId);
        assertEq(votesFor, 1);

        vm.prank(member1);
        vm.expectRevert("Already voted");
        multisig.approveProposal(proposalId);
    }


    function testExecuteProposalRevertsForNonMember() public {
        vm.prank(member1);
        uint256 proposalId = multisig.proposeUpgrade(new IDiamondCut.FacetCut[](0), address(0), "");

        vm.prank(member1);
        multisig.approveProposal(proposalId);
        vm.prank(member2);
        multisig.approveProposal(proposalId);

        vm.prank(outsider);
        vm.expectRevert("Not a multisig member");
        multisig.executeProposal(proposalId, new IDiamondCut.FacetCut[](0), address(0), "");
    }


    function testDirectDiamondCutRevertsAfterMultisigInit() public {
        SVGFacet svgFacet = new SVGFacet();
        IDiamondCut.FacetCut[] memory cuts = new IDiamondCut.FacetCut[](1);
        cuts[0] = buildAddCutByName(address(svgFacet), "SVGFacet");

        vm.expectRevert("Only multisig");
        IDiamondCut(address(diamond)).diamondCut(cuts, address(0), "");
    }
}
