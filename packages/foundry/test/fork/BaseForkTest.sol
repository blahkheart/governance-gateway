// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Test, console2 } from "forge-std/Test.sol";
import { BaseAddresses } from "./BaseAddresses.sol";
import { IUPGovernor, IUPToken, IUPTimelock } from "./interfaces/IUPGovernance.sol";
import { LogFormat } from "../utils/LogFormat.sol";

/// @notice Shared setup for Base mainnet fork tests against the live Unlock DAO contracts.
/// @dev Reads `BASE_RPC_URL`, falling back to the public Base RPC.
abstract contract BaseForkTest is Test {
    string internal constant DEFAULT_BASE_RPC = "https://mainnet.base.org";

    IUPGovernor internal governor = IUPGovernor(payable(BaseAddresses.UP_GOVERNOR));
    IUPToken internal up = IUPToken(BaseAddresses.UP_TOKEN);
    IUPTimelock internal timelock = IUPTimelock(BaseAddresses.UP_TIMELOCK);

    uint256 internal forkId;

    function setUp() public virtual {
        forkId = vm.createSelectFork(vm.envOr("BASE_RPC_URL", DEFAULT_BASE_RPC), BaseAddresses.FORK_BLOCK);

        vm.label(BaseAddresses.UP_GOVERNOR, "UPGovernor");
        vm.label(BaseAddresses.UP_TOKEN, "UPToken");
        vm.label(BaseAddresses.UP_TIMELOCK, "UPTimelock");
    }

    // ---------------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------------

    /// @dev Reads the implementation behind an EIP-1967 proxy.
    function _implementationOf(address proxy) internal view returns (address) {
        return address(uint160(uint256(vm.load(proxy, BaseAddresses.EIP1967_IMPLEMENTATION_SLOT))));
    }

    function _section(string memory title) internal pure {
        console2.log("");
        console2.log(string.concat("=== ", title, " ==="));
    }

    function _logKV(string memory key, string memory value) internal pure {
        console2.log(string.concat("  ", key, ": ", value));
    }

    function _logKV(string memory key, address value) internal pure {
        _logKV(key, vm.toString(value));
    }

    function _logKV(string memory key, uint256 value) internal pure {
        _logKV(key, vm.toString(value));
    }

    function _logKV(string memory key, bool value) internal pure {
        _logKV(key, value ? "true" : "false");
    }

    /// @dev "26,858,278.40 UP" for an 18-decimal amount.
    function _logAmount(string memory key, uint256 amount, string memory symbol) internal pure {
        _logKV(key, string.concat(LogFormat.amount(amount), " ", symbol));
    }

    /// @dev "1795132800 (2026-11-20 00:00:00 UTC)".
    function _logTimestamp(string memory key, uint256 ts) internal pure {
        _logKV(key, string.concat(vm.toString(ts), " (", LogFormat.timestamp(ts), ")"));
    }

    /// @dev "172800s (2d)".
    function _logDuration(string memory key, uint256 secs) internal pure {
        _logKV(key, string.concat(vm.toString(secs), "s (", LogFormat.duration(secs), ")"));
    }
}
