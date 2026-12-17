#!/usr/bin/env bash
# Coasys semtree demo (REAL-MOSS-DEMO.md in Data's workspace): everything up in one go.
#   1. We dev servers:  :8890 We as a Moss tool, :8891 the poll tool, :3100 We preview (AD4M mode)
#   2. a throwaway REAL AD4M executor (fresh data dir, free ports) -> $STATE/ad4m.json
#   3. REAL Moss (this checkout, dev mode) with group "Semtree demo" and tools "Polls" + "We"
# Moss shows on $DISPLAY. Without DISPLAY it runs on a private Xvfb (:77) with DevTools on :9333.
# Stop with scripts/semtree-demo-down.sh. Logs in $STATE.
set -euo pipefail
MOSS_DIR="$(cd "$(dirname "$0")/.." && pwd)"
WE_DIR="${WE_DIR:-/home/data/code/we-can-scope}"
export AD4M_SPEC_MOSS_DIR="${AD4M_SPEC_MOSS_DIR:-/home/data/code/ad4m-spec-moss}"
export AD4M_EXECUTOR="${AD4M_EXECUTOR:-/home/data/code/ad4m/target/release/ad4m-executor}"
STATE="${STATE:-/tmp/semtree-demo-$(id -un)}"
XVFB="${XVFB:-/home/data/.local/opt/xvfb/usr/bin/Xvfb}"
LOW="nice -n 19"
mkdir -p "$STATE"
"$MOSS_DIR/scripts/semtree-demo-down.sh" >/dev/null 2>&1 || true  # free the ports of an earlier run
cd "$WE_DIR/apps/we-preview"

wait_port() { for _ in $(seq 1 120); do curl -sf -o /dev/null "http://localhost:$1/" && return 0; sleep 1; done; echo "port $1 did not come up" >&2; return 1; }

echo "[1/3] We dev servers"
VITE_WEAVE_ROLE=we nohup $LOW npx vite --port 8890 --strictPort >"$STATE/we-tool.log" 2>&1 &
VITE_WEAVE_ROLE=poll-tool nohup $LOW npx vite --port 8891 --strictPort >"$STATE/poll-tool.log" 2>&1 &
nohup $LOW npx vite --port 3100 --strictPort >"$STATE/we-preview.log" 2>&1 &
wait_port 8890; wait_port 8891; wait_port 3100

echo "[2/3] AD4M executor ($AD4M_EXECUTOR)"
rm -f "$STATE/ad4m.json"
OUT="$STATE/ad4m.json" PREVIEW_PORT=3100 nohup $LOW node scripts/ad4m-demo-executor.mjs >"$STATE/ad4m.log" 2>&1 &
for _ in $(seq 1 180); do [ -s "$STATE/ad4m.json" ] && break; sleep 1; done
[ -s "$STATE/ad4m.json" ] || { echo "executor did not start, see $STATE/ad4m.log" >&2; exit 1; }

echo "[3/3] Moss ($MOSS_DIR)"
cd "$MOSS_DIR"
EXTRA=(--password-store=basic)
if [ -z "${DISPLAY:-}" ] && [ -z "${WAYLAND_DISPLAY:-}" ]; then
  nohup "$XVFB" :77 -screen 0 1600x1000x24 -nolisten tcp >"$STATE/xvfb.log" 2>&1 &
  export DISPLAY=:77
  EXTRA+=(--remote-debugging-port=9333)
fi
EXTRA+=(--ozone-platform=x11)
WAYLAND_DISPLAY= XDG_SESSION_TYPE=x11 nohup $LOW ./scripts/semtree-demo-moss.sh "${EXTRA[@]}" >"$STATE/moss.log" 2>&1 &

python3 - "$STATE/ad4m.json" <<'EOF'
import json, sys
i = json.load(open(sys.argv[1]))
print("\nMoss is starting (about 60-90 s until the group shows). Then: group 'Semtree demo' -> tools 'Polls' and 'We'.")
print("AD4M side, open in a browser:\n  " + i["preview"])
print("Executor: " + i["url"] + "  agent " + i["did"])
EOF
