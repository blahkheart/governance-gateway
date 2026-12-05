// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Vm } from "forge-std/Vm.sol";

/// @notice Pure string formatters for readable test console output.
/// @dev All times are UTC. Examples:
///      amount(26_858_278_40e16)      -> "26,858,278.40"
///      amount(1_500_000, 6)          -> "1.50"
///      timestamp(1_795_132_800)      -> "2026-11-20 00:00:00 UTC"
///      duration(172_800)             -> "2d"
///      duration(90_061)              -> "1d 1h 1m 1s"
library LogFormat {
    Vm private constant VM = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    uint256 private constant MINUTE = 60;
    uint256 private constant HOUR = 3600;
    uint256 private constant DAY = 86_400;

    // ---------------------------------------------------------------------
    // Amounts
    // ---------------------------------------------------------------------

    /// @notice 18-decimal token amount with thousands separators and 2 decimal places (truncated).
    function amount(uint256 value) internal pure returns (string memory) {
        return amount(value, 18);
    }

    /// @notice Token amount with `decimals` decimals, thousands separators and 2 decimal places (truncated).
    function amount(uint256 value, uint8 decimals) internal pure returns (string memory) {
        uint256 unit = 10 ** decimals;
        uint256 cents = decimals >= 2 ? (value % unit) / (unit / 100) : 0;
        return string.concat(withCommas(value / unit), ".", _pad2(cents));
    }

    /// @notice Integer with thousands separators, e.g. 1234567 -> "1,234,567".
    function withCommas(uint256 value) internal pure returns (string memory) {
        bytes memory digits = bytes(VM.toString(value));
        uint256 len = digits.length;
        bytes memory out = new bytes(len + (len - 1) / 3);
        uint256 j = out.length;
        for (uint256 i = 0; i < len; i++) {
            if (i > 0 && i % 3 == 0) out[--j] = ",";
            out[--j] = digits[len - 1 - i];
        }
        return string(out);
    }

    // ---------------------------------------------------------------------
    // Time
    // ---------------------------------------------------------------------

    /// @notice Unix timestamp as "YYYY-MM-DD HH:MM:SS UTC".
    function timestamp(uint256 ts) internal pure returns (string memory) {
        (uint256 year, uint256 month, uint256 day) = _civilFromDays(ts / DAY);
        uint256 secs = ts % DAY;
        return string.concat(
            VM.toString(year),
            "-",
            _pad2(month),
            "-",
            _pad2(day),
            " ",
            _pad2(secs / HOUR),
            ":",
            _pad2((secs % HOUR) / MINUTE),
            ":",
            _pad2(secs % MINUTE),
            " UTC"
        );
    }

    /// @notice Seconds as a compact duration, skipping zero parts: "2d", "4h 30m", "1d 1h 1m 1s", "0s".
    function duration(uint256 secs) internal pure returns (string memory out) {
        if (secs == 0) return "0s";
        out = _appendPart(out, secs / DAY, "d");
        out = _appendPart(out, (secs % DAY) / HOUR, "h");
        out = _appendPart(out, (secs % HOUR) / MINUTE, "m");
        out = _appendPart(out, secs % MINUTE, "s");
    }

    // ---------------------------------------------------------------------
    // Internals
    // ---------------------------------------------------------------------

    function _appendPart(string memory out, uint256 value, string memory unit) private pure returns (string memory) {
        if (value == 0) return out;
        string memory part = string.concat(VM.toString(value), unit);
        return bytes(out).length == 0 ? part : string.concat(out, " ", part);
    }

    function _pad2(uint256 value) private pure returns (string memory) {
        return value < 10 ? string.concat("0", VM.toString(value)) : VM.toString(value);
    }

    /// @dev Days since 1970-01-01 -> (year, month, day). Howard Hinnant's `civil_from_days`.
    function _civilFromDays(uint256 daysSinceEpoch) private pure returns (uint256 year, uint256 month, uint256 day) {
        uint256 z = daysSinceEpoch + 719_468;
        uint256 era = z / 146_097;
        uint256 doe = z - era * 146_097;
        uint256 yoe = (doe - doe / 1460 + doe / 36_524 - doe / 146_096) / 365;
        uint256 doy = doe - (365 * yoe + yoe / 4 - yoe / 100);
        uint256 mp = (5 * doy + 2) / 153;
        day = doy - (153 * mp + 2) / 5 + 1;
        month = mp < 10 ? mp + 3 : mp - 9;
        year = yoe + era * 400 + (month <= 2 ? 1 : 0);
    }
}
