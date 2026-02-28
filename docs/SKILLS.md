# Project-local skills

This repo installs skills into `./skills/`.

OpenClaw skill priority typically includes project/workspace skills. If your OpenClaw instance does not automatically discover `./skills`, you have two options:

## Option A (recommended): run OpenClaw from the repo directory
Many setups treat the current project directory as the workspace and load `./skills`.

## Option B: copy skills into the global skills folder

```bash
mkdir -p ~/.openclaw/skills
cp -R ./skills/cto-advisor ~/.openclaw/skills/
cp -R ./skills/seo-competitor-analysis ~/.openclaw/skills/
```

## Safety note

These skills are vendored (copied) into this repo so you can review exactly what runs.
For third-party skills that pull binaries (e.g. browser automation), pin versions and review.
