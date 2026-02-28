#!/usr/bin/env bash
set -euo pipefail

# Idempotent-ish installer for Raspberry Pi OS (Debian-based)

REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)

NODE_MAJOR=${NODE_MAJOR:-20}
OPENCLAW_NPM_PKG=${OPENCLAW_NPM_PKG:-openclaw}

echo "[pi-openclaw] Installing apt dependencies..."
sudo apt-get update
sudo apt-get install -y \
  ca-certificates curl git jq openssl \
  python3 python3-pip \
  build-essential

echo "[pi-openclaw] Installing Node.js ${NODE_MAJOR}.x (NodeSource)..."
if ! command -v node >/dev/null 2>&1 || [[ "$(node -p 'process.versions.node.split("." )[0]')" != "${NODE_MAJOR}" ]]; then
  curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | sudo -E bash -
  sudo apt-get install -y nodejs
fi

node -v
npm -v

echo "[pi-openclaw] Installing OpenClaw npm package: ${OPENCLAW_NPM_PKG}"
sudo npm install -g "${OPENCLAW_NPM_PKG}"
openclaw --version

# Install vendored skills into project-local ./skills
# (We keep vendored sources in skills/vendor and copy them into skills/<name>)
echo "[pi-openclaw] Installing vendored skills into project ./skills/..."
mkdir -p "$REPO_DIR/skills"

for skill in cto-advisor seo-competitor-analysis; do
  rm -rf "$REPO_DIR/skills/$skill"
  cp -R "$REPO_DIR/skills/vendor/$skill" "$REPO_DIR/skills/$skill"
done

echo "[pi-openclaw] Done. Next: run ./verify.sh"
