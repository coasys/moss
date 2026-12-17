#!/usr/bin/env bash
# Start Moss (dev mode) with the semtree demo group. Extra args go to Moss, e.g. --ozone-platform=headless
cd "$(dirname "$0")/.." && exec npx electron-vite dev -- --dev-config weave.dev.config.semtree-demo.ts --agent-idx 1 "$@"
