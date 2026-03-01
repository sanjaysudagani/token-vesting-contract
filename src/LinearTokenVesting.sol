// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20BalanceLike {
    function balanceOf(address account) external view returns (uint256);
}

contract LinearTokenVesting {
    error InvalidAddress();
    error InvalidDuration();
    error InvalidAllocation();
    error NothingToRelease();
    error TransferFailed();

    address public immutable TOKEN;
    address public immutable BENEFICIARY;
    uint64 public immutable START_TIMESTAMP;
    uint64 public immutable DURATION_SECONDS;
    uint64 public immutable END_TIMESTAMP;
    uint256 public immutable TOTAL_ALLOCATION;

    uint256 public released;

    event TokensReleased(address indexed beneficiary, uint256 amount, uint64 releaseTimestamp);

    constructor(
        address token_,
        address beneficiary_,
        uint64 startTimestamp_,
        uint64 durationSeconds_,
        uint256 totalAllocation_
    ) {
        if (token_ == address(0) || beneficiary_ == address(0)) revert InvalidAddress();
        if (durationSeconds_ == 0) revert InvalidDuration();
        if (totalAllocation_ == 0) revert InvalidAllocation();

        TOKEN = token_;
        BENEFICIARY = beneficiary_;
        START_TIMESTAMP = startTimestamp_;
        DURATION_SECONDS = durationSeconds_;
        END_TIMESTAMP = startTimestamp_ + durationSeconds_;
        TOTAL_ALLOCATION = totalAllocation_;
    }

    function vestedAmount(uint64 timestamp) public view returns (uint256) {
        if (timestamp <= START_TIMESTAMP) {
            return 0;
        }

        if (timestamp >= END_TIMESTAMP) {
            return TOTAL_ALLOCATION;
        }

        return (TOTAL_ALLOCATION * (timestamp - START_TIMESTAMP)) / DURATION_SECONDS;
    }

    function releasableAt(uint64 timestamp) public view returns (uint256) {
        uint256 vested = vestedAmount(timestamp);
        if (vested <= released) {
            return 0;
        }
        return vested - released;
    }

    function releasable() public view returns (uint256) {
        return releasableAt(uint64(block.timestamp));
    }

    function remainingAllocation() external view returns (uint256) {
        return TOTAL_ALLOCATION - released;
    }

    function fundingShortfall() external view returns (uint256) {
        uint256 balance = IERC20BalanceLike(TOKEN).balanceOf(address(this));
        uint256 remaining = TOTAL_ALLOCATION - released;
        if (balance >= remaining) {
            return 0;
        }
        return remaining - balance;
    }

    function release() external returns (uint256 amount) {
        amount = releasable();
        if (amount == 0) revert NothingToRelease();

        released += amount;
        _safeTransfer(TOKEN, BENEFICIARY, amount);

        emit TokensReleased(BENEFICIARY, amount, uint64(block.timestamp));
    }

    function _safeTransfer(address token_, address to, uint256 value) internal {
        (bool ok, bytes memory data) = token_.call(abi.encodeWithSignature("transfer(address,uint256)", to, value));

        if (!ok) revert TransferFailed();
        if (data.length > 0 && !abi.decode(data, (bool))) revert TransferFailed();
    }
}
