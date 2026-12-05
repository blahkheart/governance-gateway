// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { BaseForkTest } from "./BaseForkTest.sol";
import { BaseAddresses } from "./BaseAddresses.sol";

/// @notice Identity and wiring of the live UP governor, token and timelock.
contract UPGovernanceWiringTest is BaseForkTest {
    function test_GovernorIdentityAndWiring() public view {
        _section("UPGovernor");
        _logKV("address", address(governor));
        _logKV("name", governor.name());
        _logKV("version", governor.version());
        _logKV("COUNTING_MODE", governor.COUNTING_MODE());
        _logKV("CLOCK_MODE", governor.CLOCK_MODE());
        _logTimestamp("clock", governor.clock());
        _logKV("token", governor.token());
        _logKV("timelock", governor.timelock());

        assertEq(governor.name(), "UnlockProtocolGovernor");
        assertEq(governor.token(), BaseAddresses.UP_TOKEN, "governor votes token is not UP");
        assertEq(governor.timelock(), BaseAddresses.UP_TIMELOCK, "governor executor is not the UP timelock");
        assertEq(governor.CLOCK_MODE(), "mode=timestamp", "governor clock is not timestamp-based");
        assertEq(uint256(governor.clock()), block.timestamp);
    }

    function test_TokenIdentity() public view {
        _section("UPToken");
        _logKV("address", address(up));
        _logKV("name", up.name());
        _logKV("symbol", up.symbol());
        _logKV("decimals", uint256(up.decimals()));
        _logAmount("totalSupply", up.totalSupply(), "UP");
        _logKV("CLOCK_MODE", up.CLOCK_MODE());
        _logKV("owner", up.owner());

        assertEq(up.symbol(), "UP");
        assertEq(up.decimals(), 18);
        assertEq(up.totalSupply(), 1_000_000_000e18, "UP total supply is not 1B");
        // Governor and token must agree on the clock, otherwise snapshots/votes are misaligned.
        assertEq(up.CLOCK_MODE(), governor.CLOCK_MODE(), "token/governor clock mismatch");
    }

    function test_TimelockRolesAndDelay() public view {
        bytes32 proposer = timelock.PROPOSER_ROLE();
        bytes32 executor = timelock.EXECUTOR_ROLE();
        bytes32 canceller = timelock.CANCELLER_ROLE();
        bytes32 admin = timelock.TIMELOCK_ADMIN_ROLE();
        address gov = address(governor);

        _section("UPTimelock roles");
        _logKV("governor has PROPOSER_ROLE", timelock.hasRole(proposer, gov));
        _logKV("governor has CANCELLER_ROLE", timelock.hasRole(canceller, gov));
        _logKV("governor has EXECUTOR_ROLE", timelock.hasRole(executor, gov));
        _logKV("anyone can execute (EXECUTOR_ROLE -> 0x0)", timelock.hasRole(executor, address(0)));
        _logKV("timelock is its own admin", timelock.hasRole(admin, address(timelock)));
        _logDuration("minDelay", timelock.getMinDelay());

        assertTrue(timelock.hasRole(proposer, gov), "governor cannot schedule on the timelock");
        assertTrue(timelock.hasRole(executor, address(0)), "execution is not open");
        // Role changes can only happen through the timelock itself (i.e. through governance).
        assertTrue(timelock.hasRole(admin, address(timelock)), "timelock does not self-administer");
    }

    function test_TreasurySnapshot() public view {
        _section("Treasury (UPTimelock) at fork block");
        _logAmount("ETH", address(timelock).balance, "ETH");
        _logAmount("UP", up.balanceOf(address(timelock)), "UP");
        _logKV("UP token owner is timelock", up.owner() == address(timelock));

        assertEq(up.owner(), address(timelock), "UP token is not owned by the DAO timelock");
    }
}
