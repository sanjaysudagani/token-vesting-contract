# Token Vesting Contract

Production-style linear token vesting repository using Solidity, Foundry, Python, and GitHub Actions.

This project includes:
- a linear ERC-20 vesting contract
- Solidity tests with Foundry
- a Python utility to generate a vesting schedule preview
- CI automation for a DevOps-friendly delivery workflow

## Features

- single-beneficiary linear vesting
- immutable vesting configuration
- `vestedAmount`, `releasable`, `releasableAt`, `remainingAllocation`, and `fundingShortfall` helpers
- safe ERC-20 transfer handling for token release
- Python vesting schedule export utility
- GitHub Actions CI and `Makefile` automation for local and remote validation

## Tech Stack

- Solidity `0.8.24`
- Foundry
- Python `3.10+`
- GitHub Actions
- Make

## Project Structure

```text
src/
  LinearTokenVesting.sol
  MockERC20.sol

test/
  LinearTokenVesting.t.sol

scripts/
  vesting_schedule.py

.github/workflows/
  ci.yml

.env.example
deploy.sh
easy_start.sh
foundry.toml
Makefile
requirements.txt
README.md
```

## Prerequisites

- Foundry
- Python `3.10+`
- `make`
- macOS / Linux terminal, or Windows with WSL 2

Install Foundry:

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

## Beginner Method (macOS / Linux)

1. Open repo on GitHub.
2. Click `Code` -> `Download ZIP`.
3. Extract ZIP.
4. Open terminal in extracted folder.
5. Run:

```bash
chmod +x easy_start.sh
./easy_start.sh
```

What this does:
- checks local tool availability
- runs formatting validation
- runs Solidity lint checks
- builds the contract
- runs Solidity tests
- validates Python scripts
- generates a sample vesting schedule CSV in `output/`

## Manual Method (macOS / Linux)

```bash
cp .env.example .env
make ci-local
```

## Manual Method (Windows)

Use WSL 2 for Foundry-based workflows. Then run the same Linux commands inside WSL.

## Environment Variables

Copy `.env.example` to `.env` and set:

```env
RPC_URL=https://your-rpc-endpoint
PRIVATE_KEY=your_private_key_without_0x
TOKEN_ADDRESS=0xYourTokenAddress
BENEFICIARY_ADDRESS=0xYourBeneficiaryAddress
START_TIMESTAMP=1772323200
DURATION_SECONDS=31536000
TOTAL_ALLOCATION_WEI=1000000000000000000000
```

## Local DevOps Commands

```bash
make lint
make build
make test
make pycheck
make schedule
make ci-local
```

## Python Utility

Generate a vesting schedule preview:

```bash
python3 scripts/vesting_schedule.py \
  --total-allocation 1000000000000000000000 \
  --start-date 2026-03-01 \
  --duration-days 365 \
  --interval-days 30 \
  --output output/vesting-schedule.csv
```

Example CSV columns:
- `step`
- `timestamp_utc`
- `elapsed_days`
- `vested_amount_wei`
- `vested_percent`

## Deploy

If `.env` contains all required values:

```bash
chmod +x deploy.sh
./deploy.sh
```

Or pass constructor arguments directly:

```bash
./deploy.sh 0xTokenAddress 0xBeneficiaryAddress 1772323200 31536000 1000000000000000000000
```

## CI

GitHub Actions runs:
- `forge fmt --check`
- `forge lint`
- `forge build`
- `forge test -vv`
- `python3 -m py_compile scripts/*.py`
- sample Python schedule generation

## Security Notes

- audit before production deployment
- do not commit `.env`
- verify token address, beneficiary, start timestamp, duration, and allocation before deployment
- ensure the vesting contract is funded with enough tokens before calling `release`

## License

MIT. See [LICENSE](./LICENSE).
