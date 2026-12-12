#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
(
  cd ../05-deps
  npm ci --ignore-scripts --no-audit --no-fund
  npm test
)
node release.cjs build
node release.cjs check
