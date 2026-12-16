#!/usr/bin/env bash
# Testnet deploy helper for the tipjar contract.
#
# Builds the WASM, uploads and deploys it to Stellar testnet, resolves the
# native asset contract id, and initialises the contract with that token.
# The final line printed to stdout is the deployed CONTRACT_ID.
set -euo pipefail

WASM_PATH="target/wasm32v1-none/release/tipjar.wasm"
NETWORK="testnet"
SOURCE="default"

die() {
  echo "error: $*" >&2
  exit 1
}

# --- Prerequisite checks -----------------------------------------------------

if ! command -v stellar >/dev/null 2>&1; then
  die "the 'stellar' CLI was not found on PATH. Install it from https://developers.stellar.org/docs/tools/developer-tools/cli/install-stellar-cli"
fi

if ! command -v cargo >/dev/null 2>&1; then
  die "the 'cargo' toolchain was not found on PATH. Install Rust from https://rustup.rs"
fi

if ! ADDRESS=$(stellar keys address "$SOURCE" 2>/dev/null); then
  die "no '$SOURCE' identity found. Create and fund one with:
    stellar keys generate $SOURCE --network $NETWORK --fund"
fi

if ! BALANCE=$(stellar account balance --account "$ADDRESS" --network "$NETWORK" 2>/dev/null); then
  die "could not read the balance for '$SOURCE' ($ADDRESS) on $NETWORK. Make sure the identity is funded:
    stellar keys generate $SOURCE --network $NETWORK --fund"
fi

# Treat a zero XLM balance as unfunded.
if ! printf '%s' "$BALANCE" | grep -Eq '[1-9]'; then
  die "the '$SOURCE' identity ($ADDRESS) has no funds on $NETWORK. Fund it with:
    stellar keys generate $SOURCE --network $NETWORK --fund"
fi

# --- Step 1: build -----------------------------------------------------------

echo "==> Building tipjar contract (wasm32v1-none, release)" >&2
cargo build -p tipjar --target wasm32v1-none --release

if [ ! -f "$WASM_PATH" ]; then
  die "expected WASM artifact not found at $WASM_PATH"
fi

# --- Step 2: resolve native asset contract id --------------------------------

echo "==> Resolving native asset contract id on $NETWORK" >&2
TOKEN_ID=$(stellar contract id asset --asset native --network "$NETWORK")

if [ -z "$TOKEN_ID" ]; then
  die "failed to resolve the native asset contract id"
fi

# --- Step 3: deploy ----------------------------------------------------------

echo "==> Deploying contract to $NETWORK" >&2
CONTRACT_ID=$(stellar contract deploy \
  --wasm "$WASM_PATH" \
  --source "$SOURCE" \
  --network "$NETWORK")

if [ -z "$CONTRACT_ID" ]; then
  die "deployment did not return a contract id"
fi

# --- Step 4: initialise ------------------------------------------------------

echo "==> Initialising contract $CONTRACT_ID with token $TOKEN_ID" >&2
stellar contract invoke \
  --id "$CONTRACT_ID" \
  --source "$SOURCE" \
  --network "$NETWORK" \
  -- init \
  --token "$TOKEN_ID"

# --- Step 5: report ----------------------------------------------------------

echo "==> Deployed tipjar contract: $CONTRACT_ID" >&2
echo "$CONTRACT_ID"
</｜｜DSML｜｜ parameter>
</｜｜DSML｜｜ invoke>
</｜｜DSML｜｜ calls>