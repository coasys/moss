#!/usr/bin/env bash
# Stop the semtree demo's Moss (electron-vite + electron + holochain it spawned). Not the vite UIs.
for p in $(pgrep -f 'moss-semtree/node_modules/(electron/dist/electron|\.bin/electron-vite)|moss-semtree/resources/bins/'); do
  [ "$p" != "$$" ] && kill "$p" 2>/dev/null
done
sleep 2
pgrep -af 'moss-semtree/(node_modules/electron/dist/electron|resources/bins/holochain)' | head -3 || true
