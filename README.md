# pi-openclaw-pi-setup

A **project-local** installer for Raspberry Pi that installs:
- Node.js (pinned major)
- OpenClaw (global npm install)
- baseline OS dependencies
- a curated set of **vendored skills** (copied into this repo under `skills/vendor/`)

This repo is designed so you can `git clone` it on a Pi and run one command.

## What gets installed

### OS packages (apt)
- ca-certificates, curl, git, jq, openssl
- python3, python3-pip
- build-essential

### Node/OpenClaw
- Node.js **20.x** (via NodeSource)
- `openclaw` installed globally via npm

### Skills (project-local)
Installed into **this repo's** `./skills/` folder so they travel with the project:
- `cto-advisor` (vendored)
- `seo-competitor-analysis` (vendored)

> Note: `agent-browser` is **not** installed by default because it pulls a third-party npm package + Chromium download.

## Usage (on the Pi)

```bash
sudo apt-get update && sudo apt-get install -y git
git clone https://github.com/everythingeverywhere/raspberry-pi-install.git
cd raspberry-pi-install
./install.sh
```

Then verify:

```bash
./verify.sh
```

## Notes
- This installs OpenClaw via npm globally (best practice for simple Pi setups).
- Skills are copied into `./skills/` (project-local). OpenClaw should be configured to include project skills.
  If your OpenClaw build prioritizes workspace skills automatically, you're done. If not, see `docs/SKILLS.md`.
