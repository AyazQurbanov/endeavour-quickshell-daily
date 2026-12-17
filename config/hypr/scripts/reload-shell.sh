#!/usr/bin/env bash
set -Eeuo pipefail

pkill -x quickshell >/dev/null 2>&1 || true
for _ in 1 2 3 4 5; do
    if ! pgrep -x quickshell >/dev/null 2>&1; then
        break
    fi
    sleep 0.1
done

setsid -f quickshell </dev/null >/dev/null 2>&1
