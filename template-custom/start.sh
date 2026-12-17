#!/usr/bin/env bash
set -euo pipefail

# Usage: ./start.sh            normal dev server
#        ./start.sh remote     pull first, then re-check the remote every 5s while the server runs
#        ./start.sh remote <branch> [seconds]
#        PORT=3101 ./start.sh  use exactly this port (fails if it is taken)
#
# Without PORT, the server uses 3001 (the port registered for ArcGIS sign-in), or the first free port from 3000 up
# if 3001 is taken. This script never stops other servers, so several copies can run side by side.
#
# Values that you do not give on the command line come from project.config:
#   REMOTE_SYNC, REMOTE_BRANCH, REMOTE_INTERVAL. See project.config for the description of each value.
cd "$(dirname "${BASH_SOURCE[0]}")"
# shellcheck source=scripts/load-config.sh
source ./scripts/load-config.sh

REMOTE_MODE=""
if [ "${1:-}" = "remote" ] || [ "${CFG_REMOTE_SYNC:-false}" = "true" ]; then
    REMOTE_MODE=1
    [ "${1:-}" = "remote" ] && shift
    SYNC_BRANCH="${1:-${CFG_REMOTE_BRANCH:-$(git rev-parse --abbrev-ref HEAD)}}"
    SYNC_INTERVAL="${2:-${CFG_REMOTE_INTERVAL:-5}}"
fi

# Binds the port the same way as the dev server (0.0.0.0), so "free" here means that the server can start on it.
port_free() {
    node -e 'require("net").createServer().once("error", () => process.exit(1)).listen(+process.argv[1], "0.0.0.0", () => process.exit(0))' "$1"
}

if [ -n "${PORT:-}" ]; then
    if [[ ! "$PORT" =~ ^[1-9][0-9]{0,4}$ ]] || [ "$PORT" -gt 65535 ]; then
        echo "[ERROR] PORT=$PORT is not a valid port number (1-65535)." >&2
        exit 1
    fi
    if ! port_free "$PORT"; then
        echo "[ERROR] Port $PORT is not available. Stop the process that uses it, or set PORT to another port." >&2
        exit 1
    fi
else
    for PORT in 3001 {3000..3099} ""; do
        if [ -z "$PORT" ] || port_free "$PORT"; then break; fi
    done
    if [ -z "$PORT" ]; then
        echo "[ERROR] No free port from 3000 to 3099. Set PORT to a free port." >&2
        exit 1
    fi
    if [ "$PORT" != 3001 ]; then
        echo "[INFO] Port 3001 is taken. Using port $PORT. ArcGIS sign-in works only on origins registered in the portal."
    fi
fi
export PORT

echo "========================================================"
echo "  VertiGIS Studio Web SDK Development Server"
echo "  Serving: https://localtest.me:$PORT & https://localhost:$PORT"
echo "========================================================"

if [ -f "./certs/generate-cert.sh" ]; then
    bash ./certs/generate-cert.sh
fi

# Check Linux inotify limits to prevent EMFILE watcher crashes with chokidar
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    CURR_INSTANCES=$(sysctl -n fs.inotify.max_user_instances 2>/dev/null || echo 1024)
    if [ "$CURR_INSTANCES" -lt 512 ]; then
        echo "[WARN] fs.inotify.max_user_instances is low ($CURR_INSTANCES). You may encounter EMFILE errors."
        echo "       Recommended fix: sudo sysctl -w fs.inotify.max_user_instances=8192 fs.inotify.max_user_watches=524288"
    fi
fi

if [ -n "$REMOTE_MODE" ]; then
    echo "Remote mode: syncing with origin/$SYNC_BRANCH every ${SYNC_INTERVAL}s..."
    bash ./scripts/remote-sync.sh "$SYNC_BRANCH" "$SYNC_INTERVAL" --once
    bash ./scripts/remote-sync.sh "$SYNC_BRANCH" "$SYNC_INTERVAL" &
    SYNC_PID=$!
    trap 'kill $SYNC_PID 2>/dev/null || true' EXIT INT TERM
fi

echo "Starting development server (npm start)..."
npm start
