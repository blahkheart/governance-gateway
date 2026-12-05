// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import { Test } from "forge-std/Test.sol";
import { LogFormat } from "./LogFormat.sol";

contract LogFormatTest is Test {
    function test_Timestamp() public pure {
        assertEq(LogFormat.timestamp(0), "1970-01-01 00:00:00 UTC");
        assertEq(LogFormat.timestamp(951_782_400), "2000-02-29 00:00:00 UTC"); // leap day, century rule
        assertEq(LogFormat.timestamp(1_709_251_199), "2024-02-29 23:59:59 UTC");
        assertEq(LogFormat.timestamp(1_735_689_599), "2024-12-31 23:59:59 UTC");
        assertEq(LogFormat.timestamp(1_795_132_800), "2026-11-20 00:00:00 UTC"); // fork block
        assertEq(LogFormat.timestamp(1_795_996_801), "2026-11-30 00:00:01 UTC");
    }

    function test_Duration() public pure {
        assertEq(LogFormat.duration(0), "0s");
        assertEq(LogFormat.duration(59), "59s");
        assertEq(LogFormat.duration(3600), "1h");
        assertEq(LogFormat.duration(5400), "1h 30m");
        assertEq(LogFormat.duration(86_401), "1d 1s");
        assertEq(LogFormat.duration(90_061), "1d 1h 1m 1s");
        assertEq(LogFormat.duration(172_800), "2d");
    }

    function test_Amount() public pure {
        assertEq(LogFormat.amount(0), "0.00");
        assertEq(LogFormat.amount(1e18), "1.00");
        assertEq(LogFormat.amount(6_431_220_781_814_201_863), "6.43");
        assertEq(LogFormat.amount(26_858_278_409_555_449_632_244_760), "26,858,278.40");
        assertEq(LogFormat.amount(1_000_000_000e18), "1,000,000,000.00");
        assertEq(LogFormat.amount(1_500_000, 6), "1.50"); // USDC-style decimals
        assertEq(LogFormat.amount(7, 0), "7.00");
    }

    function test_WithCommas() public pure {
        assertEq(LogFormat.withCommas(0), "0");
        assertEq(LogFormat.withCommas(999), "999");
        assertEq(LogFormat.withCommas(1000), "1,000");
        assertEq(LogFormat.withCommas(123_456_789), "123,456,789");
    }
}
