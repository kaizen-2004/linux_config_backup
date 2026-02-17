#!/usr/bin/env bash
set -euo pipefail

if ! command -v cliphist >/dev/null 2>&1; then
    exit 0
fi

if ! command -v wl-paste >/dev/null 2>&1; then
    exit 0
fi

if ! pgrep -af "wl-paste --type text --watch cliphist store" >/dev/null 2>&1; then
    nohup wl-paste --type text --watch cliphist store </dev/null >/dev/null 2>&1 &
fi

if ! pgrep -af "wl-paste --type image --watch cliphist store" >/dev/null 2>&1; then
    nohup wl-paste --type image --watch cliphist store </dev/null >/dev/null 2>&1 &
fi
