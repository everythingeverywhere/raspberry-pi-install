#!/usr/bin/env bash
set -euo pipefail

echo "== Versions =="
node -v
npm -v
openclaw --version

echo
echo "== Skills folder =="
ls -la "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills" || true

echo
echo "== OpenClaw status =="
openclaw status || true
openclaw gateway status || true
