// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { BaseForkTest } from "./BaseForkTest.sol";
import { BaseAddresses } from "./BaseAddresses.sol";

/// @notice Checks the fork's chain, block and DAO contract deployments.
contract UPForkSetupTest is BaseForkTest {
    function test_ForkIsBaseMainnetAtPinnedBlock() public view {
        _section("Fork");
        _logKV("chainid", vm.getChainId());
        _logKV("block.number", block.number);
        _logTimestamp("block.timestamp", block.timestamp);

        assertEq(vm.getChainId(), BaseAddresses.BASE_CHAIN_ID, "not Base mainnet");
        assertEq(block.number, BaseAddresses.FORK_BLOCK, "fork not pinned to FORK_BLOCK");
        assertEq(block.timestamp, BaseAddresses.FORK_TIMESTAMP, "unexpected fork timestamp");
    }

    function test_DaoContractsHaveCode() public view {
        assertGt(BaseAddresses.UP_GOVERNOR.code.length, 0, "governor has no code");
        assertGt(BaseAddresses.UP_TOKEN.code.length, 0, "token has no code");
        assertGt(BaseAddresses.UP_TIMELOCK.code.length, 0, "timelock has no code");
    }

    function test_DaoContractsAreProxiesWithKnownImplementations() public view {
        address govImpl = _implementationOf(BaseAddresses.UP_GOVERNOR);
        address tokenImpl = _implementationOf(BaseAddresses.UP_TOKEN);
        address timelockImpl = _implementationOf(BaseAddresses.UP_TIMELOCK);

        _section("Proxy implementations (EIP-1967)");
        _logKV("UPGovernor", govImpl);
        _logKV("UPToken", tokenImpl);
        _logKV("UPTimelock", timelockImpl);

        assertEq(govImpl, BaseAddresses.UP_GOVERNOR_IMPL, "governor implementation changed");
        assertEq(tokenImpl, BaseAddresses.UP_TOKEN_IMPL, "token implementation changed");
        assertEq(timelockImpl, BaseAddresses.UP_TIMELOCK_IMPL, "timelock implementation changed");
    }
}
