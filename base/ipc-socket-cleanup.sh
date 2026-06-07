#!/bin/bash
# On first call, relaunch self under nohup in the background and exit so
# postStartCommand returns immediately. The relaunched copy (with _IPC_DAEMON=1)
# runs the actual loop as an orphan reparented to PID 1.
if [ -z "${_IPC_DAEMON:-}" ]; then
    _IPC_DAEMON=1 nohup "$0" >/dev/null 2>&1 &
    exit 0
fi

# VS Code creates IPC socket files at multiple startup phases, some appearing
# 60+ seconds after attachment. Run 10 passes at 30s intervals (5 min total).
for i in $(seq 1 10); do
    sleep 30
    find /tmp /run/user -maxdepth 2 \( \
        -name 'vscode-ipc-*.sock'               -o \
        -name 'vscode-git-*.sock'               -o \
        -name 'vscode-remote-containers-*.sock' \
    \) -delete 2>/dev/null || true
done
