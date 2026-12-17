#!/usr/bin/env bash
# Stop everything semtree-demo-up.sh started: Moss (+ its holochain/lair), the AD4M demo executor,
# the three We vite servers, and the private Xvfb. Matches on paths/ports only, never on this script.
me=$$
pids=$(pgrep -f 'moss-semtree/(node_modules/(electron/dist/electron|\.bin/electron-vite)|resources/bins/)|scripts/ad4m-demo-executor\.mjs|vite\.js --port (8890|8891|3100) |npx vite --port (8890|8891|3100) |Xvfb :77' || true)
for p in $pids; do [ "$p" != "$me" ] && kill "$p" 2>/dev/null || true; done
sleep 3
# the demo executor's child (started by ad4m-demo-executor.mjs) exits with it; check leftovers:
pgrep -af 'ad4m-executor run --app-data-path .*we-live-web-' | grep -v pgrep || true
echo "stopped"
