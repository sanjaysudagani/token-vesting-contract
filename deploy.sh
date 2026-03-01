#!/usr/bin/env bash
set -euo pipefail

if [ -f ".env" ]; then
  set -a
  . ./.env
  set +a
fi

if ! command -v forge >/dev/null 2>&1; then
  echo "forge is not installed. Install Foundry and try again."
  exit 1
fi

if [ -z "${RPC_URL:-}" ] || [ -z "${PRIVATE_KEY:-}" ]; then
  echo "Set RPC_URL and PRIVATE_KEY in .env before deploying."
  exit 1
fi

if [ "$#" -eq 5 ]; then
  TOKEN_ADDRESS="$1"
  BENEFICIARY_ADDRESS="$2"
  START_TIMESTAMP="$3"
  DURATION_SECONDS="$4"
  TOTAL_ALLOCATION_WEI="$5"
elif [ "$#" -eq 0 ]; then
  : "${TOKEN_ADDRESS:?Set TOKEN_ADDRESS in .env or pass it as an argument.}"
  : "${BENEFICIARY_ADDRESS:?Set BENEFICIARY_ADDRESS in .env or pass it as an argument.}"
  : "${START_TIMESTAMP:?Set START_TIMESTAMP in .env or pass it as an argument.}"
  : "${DURATION_SECONDS:?Set DURATION_SECONDS in .env or pass it as an argument.}"
  : "${TOTAL_ALLOCATION_WEI:?Set TOTAL_ALLOCATION_WEI in .env or pass it as an argument.}"
else
  echo "Usage:"
  echo "  ./deploy.sh"
  echo "  ./deploy.sh <TOKEN_ADDRESS> <BENEFICIARY_ADDRESS> <START_TIMESTAMP> <DURATION_SECONDS> <TOTAL_ALLOCATION_WEI>"
  exit 1
fi

echo "Deploying LinearTokenVesting with:"
echo "  TOKEN_ADDRESS=${TOKEN_ADDRESS}"
echo "  BENEFICIARY_ADDRESS=${BENEFICIARY_ADDRESS}"
echo "  START_TIMESTAMP=${START_TIMESTAMP}"
echo "  DURATION_SECONDS=${DURATION_SECONDS}"
echo "  TOTAL_ALLOCATION_WEI=${TOTAL_ALLOCATION_WEI}"

forge create src/LinearTokenVesting.sol:LinearTokenVesting \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --constructor-args \
  "$TOKEN_ADDRESS" \
  "$BENEFICIARY_ADDRESS" \
  "$START_TIMESTAMP" \
  "$DURATION_SECONDS" \
  "$TOTAL_ALLOCATION_WEI"
