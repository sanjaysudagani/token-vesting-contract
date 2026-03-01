#!/usr/bin/env bash
set -euo pipefail

if ! command -v forge >/dev/null 2>&1; then
  echo "forge is not installed. Install Foundry and try again."
  exit 1
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 is not installed. Install Python 3.10+ and try again."
  exit 1
fi

if ! command -v make >/dev/null 2>&1; then
  echo "make is not installed. Install command line build tools and try again."
  exit 1
fi

make ci-local

echo ""
echo "Done."
echo "Sample vesting schedule written to output/sample-vesting-schedule.csv"
