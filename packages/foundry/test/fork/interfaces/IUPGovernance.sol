// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { IGovernor } from "@openzeppelin/contracts/governance/IGovernor.sol";
import { IVotes } from "@openzeppelin/contracts/governance/utils/IVotes.sol";
import { IERC20Metadata } from "@openzeppelin/contracts/token/ERC20/extensions/IERC20Metadata.sol";

/// @notice UPGovernor (OZ v5 GovernorUpgradeable + Settings/CountingSimple/Votes/QuorumFraction/TimelockControl).
/// @dev `token()` and `timelock()` come from the GovernorVotes / GovernorTimelockControl extensions,
///      which are not part of the core IGovernor interface.
interface IUPGovernor is IGovernor {
    function token() external view returns (address);
    function timelock() external view returns (address);
}

/// @notice UPToken: ERC20 + Permit + Votes (timestamp clock) + Ownable, upgradeable.
interface IUPToken is IERC20Metadata, IVotes {
    function owner() external view returns (address);
    function CLOCK_MODE() external view returns (string memory);
    function clock() external view returns (uint48);
}

/// @notice UPTimelock on Base is an OZ v4 TimelockControllerUpgradeable: its admin role is
///         `TIMELOCK_ADMIN_ROLE` (v5 uses `DEFAULT_ADMIN_ROLE`), so the v5 TimelockController type
///         is not used here.
interface IUPTimelock {
    function TIMELOCK_ADMIN_ROLE() external view returns (bytes32);
    function PROPOSER_ROLE() external view returns (bytes32);
    function EXECUTOR_ROLE() external view returns (bytes32);
    function CANCELLER_ROLE() external view returns (bytes32);
    function hasRole(bytes32 role, address account) external view returns (bool);
    function getMinDelay() external view returns (uint256);
}
