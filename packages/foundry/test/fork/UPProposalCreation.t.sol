// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { console2 } from "forge-std/Test.sol";
import { IGovernor } from "@openzeppelin/contracts/governance/IGovernor.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { BaseForkTest } from "./BaseForkTest.sol";

/// @notice Proposal creation on the live UP governor.
contract UPProposalCreationTest is BaseForkTest {
    uint256 internal constant PROPOSER_FUNDING = 10_000_000e18;

    address internal proposer = makeAddr("proposer");
    address internal recipient = makeAddr("recipient");

    function setUp() public override {
        super.setUp();

        // Fund from the treasury, then self-delegate: ERC20Votes only counts delegated balances.
        vm.prank(address(timelock));
        assertTrue(up.transfer(proposer, PROPOSER_FUNDING));
        vm.prank(proposer);
        up.delegate(proposer);

        // The governor checks the proposer's votes at `clock() - 1`, so move time (and a block) forward.
        vm.warp(block.timestamp + 1);
        vm.roll(block.number + 1);
    }

    function test_CreateProposal() public {
        (address[] memory targets, uint256[] memory values, bytes[] memory calldatas, string memory description) =
            _sampleProposal();
        bytes32 descriptionHash = keccak256(bytes(description));
        uint256 expectedId = governor.hashProposal(targets, values, calldatas, descriptionHash);

        _section("Proposer");
        _logKV("address", proposer);
        _logAmount("UP balance", up.balanceOf(proposer), "UP");
        _logKV("delegates", up.delegates(proposer));
        _logAmount("current votes", up.getVotes(proposer), "UP");

        vm.expectRevert(abi.encodeWithSelector(IGovernor.GovernorNonexistentProposal.selector, expectedId));
        governor.state(expectedId);

        vm.prank(proposer);
        uint256 proposalId = governor.propose(targets, values, calldatas, description);

        _section("Proposal created");
        console2.log("  proposalId:", proposalId);
        _logKV("state", _stateName(governor.state(proposalId)));
        _logKV("proposer", governor.proposalProposer(proposalId));
        _logTimestamp("created at", block.timestamp);
        _logTimestamp("snapshot (vote start)", governor.proposalSnapshot(proposalId));
        _logTimestamp("deadline (vote end)", governor.proposalDeadline(proposalId));
        _logKV("needs queuing", governor.proposalNeedsQueuing(proposalId));

        assertEq(proposalId, expectedId, "id must equal hashProposal(targets, values, calldatas, descHash)");
        assertEq(uint8(governor.state(proposalId)), uint8(IGovernor.ProposalState.Pending));
        assertEq(governor.proposalProposer(proposalId), proposer);
        assertGt(governor.proposalDeadline(proposalId), governor.proposalSnapshot(proposalId));
        assertTrue(governor.proposalNeedsQueuing(proposalId), "timelocked governor proposals must be queued");
    }

    function test_SameProposalCannotBeCreatedTwice() public {
        (address[] memory targets, uint256[] memory values, bytes[] memory calldatas, string memory description) =
            _sampleProposal();

        vm.startPrank(proposer);
        uint256 proposalId = governor.propose(targets, values, calldatas, description);

        vm.expectRevert(
            abi.encodeWithSelector(
                IGovernor.GovernorUnexpectedProposalState.selector,
                proposalId,
                IGovernor.ProposalState.Pending,
                bytes32(0)
            )
        );
        governor.propose(targets, values, calldatas, description);
        vm.stopPrank();
    }

    /// @dev Sample action: the timelock transfers 1 UP to `recipient`.
    function _sampleProposal()
        internal
        view
        returns (address[] memory targets, uint256[] memory values, bytes[] memory calldatas, string memory description)
    {
        targets = new address[](1);
        values = new uint256[](1);
        calldatas = new bytes[](1);

        targets[0] = address(up);
        values[0] = 0;
        calldatas[0] = abi.encodeCall(IERC20.transfer, (recipient, 1e18));
        description = "Test proposal: transfer 1 UP";
    }

    function _stateName(IGovernor.ProposalState s) internal pure returns (string memory) {
        string[8] memory names =
            ["Pending", "Active", "Canceled", "Defeated", "Succeeded", "Queued", "Expired", "Executed"];
        return names[uint8(s)];
    }
}
