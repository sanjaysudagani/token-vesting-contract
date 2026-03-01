// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {LinearTokenVesting} from "../src/LinearTokenVesting.sol";
import {MockERC20} from "../src/MockERC20.sol";

interface Vm {
    function warp(uint256 newTimestamp) external;
}

contract LinearTokenVestingTest {
    Vm internal constant VM = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    uint64 internal constant START = 1_772_323_200;
    uint64 internal constant DURATION = 365 days;
    uint256 internal constant TOTAL_ALLOCATION = 1_000 ether;

    function testConstructorStoresImmutableConfig() external {
        (MockERC20 token, LinearTokenVesting vesting) = _deployFixture(TOTAL_ALLOCATION);

        _assertEq(vesting.TOKEN(), address(token), "token mismatch");
        _assertEq(vesting.BENEFICIARY(), address(0xBEEF), "beneficiary mismatch");
        _assertEq(uint256(vesting.START_TIMESTAMP()), uint256(START), "start mismatch");
        _assertEq(uint256(vesting.DURATION_SECONDS()), uint256(DURATION), "duration mismatch");
        _assertEq(uint256(vesting.END_TIMESTAMP()), uint256(START + DURATION), "end mismatch");
        _assertEq(vesting.TOTAL_ALLOCATION(), TOTAL_ALLOCATION, "allocation mismatch");
    }

    function testVestedAmountIsZeroBeforeStart() external {
        (, LinearTokenVesting vesting) = _deployFixture(TOTAL_ALLOCATION);
        _assertEq(vesting.vestedAmount(START - 1), 0, "vested should be zero before start");
        _assertEq(vesting.vestedAmount(START), 0, "vested should be zero at start");
    }

    function testHalfwayReleaseTransfersHalfAllocation() external {
        (MockERC20 token, LinearTokenVesting vesting) = _deployFixture(TOTAL_ALLOCATION);

        VM.warp(START + (DURATION / 2));

        uint256 releasable = vesting.releasable();
        _assertEq(releasable, TOTAL_ALLOCATION / 2, "unexpected releasable amount");

        uint256 releasedAmount = vesting.release();
        _assertEq(releasedAmount, TOTAL_ALLOCATION / 2, "unexpected released amount");
        _assertEq(token.balanceOf(address(0xBEEF)), TOTAL_ALLOCATION / 2, "beneficiary received wrong amount");
        _assertEq(vesting.released(), TOTAL_ALLOCATION / 2, "released state mismatch");
    }

    function testFinalReleaseTransfersRemainingAmount() external {
        (MockERC20 token, LinearTokenVesting vesting) = _deployFixture(TOTAL_ALLOCATION);

        VM.warp(START + (DURATION / 2));
        vesting.release();

        VM.warp(START + DURATION + 1);
        uint256 releasedAmount = vesting.release();

        _assertEq(releasedAmount, TOTAL_ALLOCATION / 2, "remaining release mismatch");
        _assertEq(token.balanceOf(address(0xBEEF)), TOTAL_ALLOCATION, "beneficiary total mismatch");
        _assertEq(vesting.released(), TOTAL_ALLOCATION, "released total mismatch");
        _assertEq(vesting.releasable(), 0, "nothing should remain releasable");
    }

    function testFundingShortfallTracksMissingTokens() external {
        MockERC20 token = new MockERC20("Mock Token", "MOCK");
        LinearTokenVesting vesting =
            new LinearTokenVesting(address(token), address(0xBEEF), START, DURATION, TOTAL_ALLOCATION);

        token.mint(address(vesting), 400 ether);

        _assertEq(vesting.fundingShortfall(), 600 ether, "shortfall mismatch");
    }

    function testReleaseRevertsWhenNothingIsVested() external {
        (, LinearTokenVesting vesting) = _deployFixture(TOTAL_ALLOCATION);
        VM.warp(START - 10);

        try vesting.release() {
            revert("expected revert");
        } catch (bytes memory err) {
            _assertCustomError(err, LinearTokenVesting.NothingToRelease.selector);
        }
    }

    function testReleaseRevertsWhenContractIsUnderfunded() external {
        MockERC20 token = new MockERC20("Mock Token", "MOCK");
        LinearTokenVesting vesting =
            new LinearTokenVesting(address(token), address(0xBEEF), START, DURATION, TOTAL_ALLOCATION);

        token.mint(address(vesting), 100 ether);

        VM.warp(START + DURATION + 1);

        try vesting.release() {
            revert("expected revert");
        } catch (bytes memory err) {
            _assertCustomError(err, LinearTokenVesting.TransferFailed.selector);
        }
    }

    function _deployFixture(uint256 allocation) internal returns (MockERC20 token, LinearTokenVesting vesting) {
        token = new MockERC20("Mock Token", "MOCK");
        vesting = new LinearTokenVesting(address(token), address(0xBEEF), START, DURATION, allocation);
        token.mint(address(vesting), allocation);
    }

    function _assertEq(uint256 left, uint256 right, string memory message) internal pure {
        require(left == right, message);
    }

    function _assertEq(address left, address right, string memory message) internal pure {
        require(left == right, message);
    }

    function _assertCustomError(bytes memory err, bytes4 selector) internal pure {
        require(err.length >= 4, "revert data too short");
        bytes4 actual;
        assembly {
            actual := mload(add(err, 32))
        }
        require(actual == selector, "unexpected custom error");
    }
}
