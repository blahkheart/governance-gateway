// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @notice Live Unlock DAO contracts on Base mainnet and the block the fork tests are pinned to.
/// @dev Sources:
///  - Governor: unlock-protocol/unlock `packages/networks/src/networks/base.ts` -> `dao.governor`
///  - Token:    `governor.token()` (also listed as UP in the same networks file)
///  - Timelock: `governor.timelock()`
///  All three are proxies (EIP-1967); implementation addresses below were read at FORK_BLOCK.
library BaseAddresses {
    uint256 internal constant BASE_CHAIN_ID = 8453;

    /// @dev First Base block with timestamp >= 2026-11-20T00:00:00Z.
    uint256 internal constant FORK_BLOCK = 59_712_122;
    uint256 internal constant FORK_TIMESTAMP = 1_795_132_800;

    address internal constant UP_GOVERNOR = 0x65bA0624403Fc5Ca2b20479e9F626eD4D78E0aD9;
    address internal constant UP_TOKEN = 0xaC27fa800955849d6D17cC8952Ba9dD6EAA66187;
    address internal constant UP_TIMELOCK = 0xB34567C4cA697b39F72e1a8478f285329A98ed1b;

    address internal constant UP_GOVERNOR_IMPL = 0x6ac91d932B575E16c3d724Eb43FBc9CE7bF5F7f2;
    address internal constant UP_TOKEN_IMPL = 0xF52ce8bc8B9a1EC76C2c46008216a357812da67D;
    address internal constant UP_TIMELOCK_IMPL = 0x4473B159a3a7a14FC0F3F266a572d595B4906846;

    /// @dev keccak256("eip1967.proxy.implementation") - 1
    bytes32 internal constant EIP1967_IMPLEMENTATION_SLOT =
        0x360894a13ba1a3210667c828492db98dca3e2076cc3735a920a3ca505d382bbc;
}
