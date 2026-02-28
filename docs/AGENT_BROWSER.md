# agent-browser (opt-in)

We do **not** install agent-browser by default.
It pulls a third-party npm package and downloads Chromium.

If you explicitly want it on the Pi:

```bash
sudo npm install -g agent-browser
agent-browser install --with-deps
```

Consider pinning a version:

```bash
sudo npm install -g agent-browser@<version>
```
