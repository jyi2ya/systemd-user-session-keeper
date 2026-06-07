#!/bin/bash
# Keeps a logind session alive via SSH to localhost for systemd --user.
# Intended for crontab @reboot.
#
# Usage in crontab:
#   @reboot ~/.local/bin/systemd-session-keeper.sh

# systemd --user 可以允许非特权用户用 systemd 管理服务
# 但是只有在 enable-linger 的时候，非特权的 systemd 才能在开机启动
# 否则当用户 logout 的时候，这些服务都会被停下来
# 我草，但是 crontab 有个 @reboot 功能可以在开机的时候执行一条命令
# 那我用 crontab 开机的时候 ssh 自己是不是就能把 systemd 的东西拉起来了

set -euo pipefail

LOG_FILE="$HOME/tmp/systemd-session-keeper.log"
MAX_DELAY=3600
INITIAL_DELAY=2

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') $*" >> "$LOG_FILE"
}

LOCK_FILE="$HOME/tmp/systemd-session-keeper.lock"

daemonize() {
    set +u
    if [ "$1" != "--daemonized" ]; then
        nohup "$0" --daemonized >> "$LOG_FILE" 2>&1 &
        exit 0
    fi
    set -u
}

daemonize "$@"

exec 200>"$LOCK_FILE"
if ! flock -n 200; then
    log "Another instance is already running, exiting."
    exit 0
fi

log "systemd-user-session-keeper started (PID $$)"

delay=$INITIAL_DELAY

while true; do
    if ssh -o BatchMode=yes -o ConnectTimeout=10 -o ServerAliveInterval=60 -o ServerAliveCountMax=3 -o StrictHostKeyChecking=accept-new -N -T "$(whoami)@localhost" 2>> "$LOG_FILE"; then
        log "SSH session ended, will retry."
        delay=$INITIAL_DELAY
    else
        log "SSH connection failed (exit $?), retrying in ${delay}s."
    fi

    sleep "$delay"
    delay=$(( delay * 2 ))
    if [ "$delay" -gt "$MAX_DELAY" ]; then
        delay=$MAX_DELAY
    fi
done
