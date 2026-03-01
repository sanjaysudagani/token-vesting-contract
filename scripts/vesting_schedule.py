#!/usr/bin/env python3
"""Generate a vesting schedule preview CSV for a linear token vesting plan."""

from __future__ import annotations

import argparse
import csv
from datetime import datetime, timedelta, timezone
from decimal import Decimal, ROUND_DOWN
from pathlib import Path


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Generate a vesting schedule preview CSV for a linear token vesting contract."
    )
    parser.add_argument("--total-allocation", required=True, type=int, help="Total token allocation in wei")
    parser.add_argument("--start-date", required=True, help="UTC start date in YYYY-MM-DD format")
    parser.add_argument("--duration-days", required=True, type=int, help="Total vesting duration in days")
    parser.add_argument(
        "--interval-days",
        type=int,
        default=30,
        help="Days between schedule checkpoints",
    )
    parser.add_argument("--output", default="output/vesting-schedule.csv", help="Output CSV path")
    return parser.parse_args()


def parse_start_date(value: str) -> datetime:
    return datetime.strptime(value, "%Y-%m-%d").replace(tzinfo=timezone.utc)


def vested_amount(total_allocation: int, elapsed_days: int, duration_days: int) -> int:
    if elapsed_days <= 0:
        return 0
    if elapsed_days >= duration_days:
        return total_allocation
    return (total_allocation * elapsed_days) // duration_days


def percent(value: int, total: int) -> str:
    if total == 0:
        return "0.00"
    ratio = (Decimal(value) * Decimal("100")) / Decimal(total)
    return str(ratio.quantize(Decimal("0.01"), rounding=ROUND_DOWN))


def generate_rows(
    *,
    total_allocation: int,
    start_date: datetime,
    duration_days: int,
    interval_days: int,
) -> list[dict[str, object]]:
    rows: list[dict[str, object]] = []
    step = 0
    elapsed_days = 0

    while elapsed_days < duration_days:
        vested = vested_amount(total_allocation, elapsed_days, duration_days)
        timestamp = start_date + timedelta(days=elapsed_days)
        rows.append(
            {
                "step": step,
                "timestamp_utc": timestamp.isoformat(),
                "elapsed_days": elapsed_days,
                "vested_amount_wei": vested,
                "vested_percent": percent(vested, total_allocation),
            }
        )
        step += 1
        elapsed_days += interval_days

    final_timestamp = start_date + timedelta(days=duration_days)
    rows.append(
        {
            "step": step,
            "timestamp_utc": final_timestamp.isoformat(),
            "elapsed_days": duration_days,
            "vested_amount_wei": total_allocation,
            "vested_percent": "100.00",
        }
    )
    return rows


def write_csv(rows: list[dict[str, object]], output_path: Path) -> None:
    output_path.parent.mkdir(parents=True, exist_ok=True)
    with output_path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(
            handle,
            fieldnames=[
                "step",
                "timestamp_utc",
                "elapsed_days",
                "vested_amount_wei",
                "vested_percent",
            ],
        )
        writer.writeheader()
        writer.writerows(rows)


def main() -> None:
    args = parse_args()
    if args.duration_days <= 0:
        raise ValueError("duration-days must be greater than 0")
    if args.interval_days <= 0:
        raise ValueError("interval-days must be greater than 0")
    if args.total_allocation <= 0:
        raise ValueError("total-allocation must be greater than 0")

    start_date = parse_start_date(args.start_date)
    rows = generate_rows(
        total_allocation=args.total_allocation,
        start_date=start_date,
        duration_days=args.duration_days,
        interval_days=args.interval_days,
    )

    output_path = Path(args.output)
    write_csv(rows, output_path)

    print("Token Vesting Schedule Generator")
    print("-------------------------------")
    print(f"Start date (UTC): {start_date.isoformat()}")
    print(f"Duration (days): {args.duration_days}")
    print(f"Interval (days): {args.interval_days}")
    print(f"Total allocation (wei): {args.total_allocation}")
    print(f"Output CSV: {output_path.resolve()}")


if __name__ == "__main__":
    main()
