#!/usr/bin/env bash
set -euo pipefail

# Standard-ish installer for Raspberry Pi OS (Debian-based)
# - logs to ./install.sh.log
# - waits for internet
# - installs Node.js (NodeSource)
# - installs OpenClaw globally
# - guarantees `openclaw` is on PATH by symlinking into /usr/local/bin and adding /etc/profile.d snippet

REPO_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
LOG="$REPO_DIR/install.sh.log"

# log everything
exec > >(tee -a "$LOG") 2>&1

echo "[pi-openclaw] start $(date -Is)"

NODE_MAJOR=${NODE_MAJOR:-20}
OPENCLAW_NPM_PKG=${OPENCLAW_NPM_PKG:-openclaw}

wait_for_internet() {
  local timeout_s=${1:-600}
  local start
  start=$(date +%s)
  echo "[pi-openclaw] waiting for internet (timeout ${timeout_s}s)"
  while true; do
    if curl -fsS --max-time 5 https://deb.debian.org/ >/dev/null 2>&1; then
      echo "[pi-openclaw] internet OK"
      return 0
    fi
    sleep 3
    if (( $(date +%s) - start > timeout_s )); then
      echo "[pi-openclaw] internet NOT ready after ${timeout_s}s" >&2
      return 1
    fi
  done
}

wait_for_internet 900 || true

echo "[pi-openclaw] Installing apt dependencies..."
sudo apt-get update
sudo apt-get install -y \
  ca-certificates curl git jq openssl \
  python3 python3-pip \
  build-essential

echo "[pi-openclaw] Installing Node.js ${NODE_MAJOR}.x (NodeSource)..."
need_node=1
if command -v node >/dev/null 2>&1; then
  major=$(node -p 'process.versions.node.split(".")[0]' 2>/dev/null || echo "")
  if [[ "$major" == "$NODE_MAJOR" ]]; then
    need_node=0
  fi
fi

if [[ "$need_node" == "1" ]]; then
  curl -fsSL "https://deb.nodesource.com/setup_${NODE_MAJOR}.x" | sudo -E bash -
  sudo apt-get install -y nodejs
fi

echo "[pi-openclaw] node: $(command -v node)"
node -v
npm -v

# Ensure npm global bin is discoverable
NPM_PREFIX=$(npm config get prefix)
echo "[pi-openclaw] npm prefix: $NPM_PREFIX"

# Put prefix/bin on PATH system-wide
sudo install -d -m 0755 /etc/profile.d
sudo tee /etc/profile.d/npm-global.sh >/dev/null <<EOF
# Added by pi-openclaw-pi-setup
export PATH="$NPM_PREFIX/bin:\$PATH"
EOF

# Make sure current shell sees it too
export PATH="$NPM_PREFIX/bin:$PATH"

echo "[pi-openclaw] Installing OpenClaw npm package: ${OPENCLAW_NPM_PKG}"
sudo npm install -g "${OPENCLAW_NPM_PKG}"

# Ensure `openclaw` command resolves (symlink into /usr/local/bin as a belt-and-suspenders)
OPENCLAW_BIN="$NPM_PREFIX/bin/openclaw"
if [[ -x "$OPENCLAW_BIN" ]]; then
  sudo install -d -m 0755 /usr/local/bin
  sudo ln -sf "$OPENCLAW_BIN" /usr/local/bin/openclaw
fi

hash -r || true

if ! command -v openclaw >/dev/null 2>&1; then
  echo "[pi-openclaw] ERROR: openclaw not found on PATH after install" >&2
  echo "[pi-openclaw] PATH=$PATH" >&2
  ls -la "$NPM_PREFIX/bin" | head -n 50 || true
  exit 1
fi

openclaw --version

# Install vendored skills into project-local ./skills
# (We keep vendored sources in skills/vendor and copy them into skills/<name>)
echo "[pi-openclaw] Installing vendored skills into project ./skills/..."
mkdir -p "$REPO_DIR/skills"

for skill in cto-advisor seo-competitor-analysis; do
  rm -rf "$REPO_DIR/skills/$skill"
  cp -R "$REPO_DIR/skills/vendor/$skill" "$REPO_DIR/skills/$skill"
done

echo "[pi-openclaw] done $(date -Is)"
echo "[pi-openclaw] Next: open a new shell (or reboot) so /etc/profile.d loads, then run ./verify.sh"
