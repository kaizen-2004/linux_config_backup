#!/usr/bin/env bash
set -euo pipefail

STATE_FILE="/tmp/waybar_pomodoro.state"
FOCUS_SECONDS=1500
BREAK_SECONDS=300

cmd="${1:-status}"

has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

notify() {
    if has_cmd notify-send; then
        notify-send -a "Pomodoro" "$1" "$2"
    fi
}

write_state() {
    cat >"$STATE_FILE" <<EOF
mode=$1
start=$2
duration=$3
paused=$4
remaining=$5
EOF
}

read_state() {
    if [ -f "$STATE_FILE" ]; then
        # shellcheck disable=SC1090
        . "$STATE_FILE"
    else
        mode="off"
        start=0
        duration=$FOCUS_SECONDS
        paused=0
        remaining=$FOCUS_SECONDS
    fi
}

format_time() {
    local total="$1"
    if [ "$total" -lt 0 ]; then
        total=0
    fi
    printf '%02d:%02d' "$((total / 60))" "$((total % 60))"
}

switch_to_mode() {
    local target="$1"
    local now
    now="$(date +%s)"

    if [ "$target" = "focus" ]; then
        mode="focus"
        duration=$FOCUS_SECONDS
        remaining=$FOCUS_SECONDS
        paused=0
        start=$now
    else
        mode="break"
        duration=$BREAK_SECONDS
        remaining=$BREAK_SECONDS
        paused=0
        start=$now
    fi
}

sync_mode_if_elapsed() {
    local now="$1"
    local left

    if [ "$mode" = "off" ] || [ "$paused" -eq 1 ]; then
        return
    fi

    left=$((duration - (now - start)))
    if [ "$left" -gt 0 ]; then
        return
    fi

    if [ "$mode" = "focus" ]; then
        switch_to_mode "break"
        notify "Break started" "Focus complete. Take five minutes."
    else
        switch_to_mode "focus"
        notify "Focus started" "Break complete. Back to work."
    fi
}

status() {
    read_state
    local now
    now="$(date +%s)"

    sync_mode_if_elapsed "$now"

    local text class tooltip left
    if [ "$mode" = "off" ]; then
        text="P 25:00"
        class="off"
        tooltip="Pomodoro stopped (left-click to start)"
    elif [ "$paused" -eq 1 ]; then
        text="II $(format_time "$remaining")"
        class="paused"
        tooltip="Pomodoro paused (left-click to resume)"
    else
        left=$((duration - (now - start)))
        if [ "$left" -lt 0 ]; then
            left=0
        fi
        if [ "$mode" = "focus" ]; then
            text="F $(format_time "$left")"
            class="focus"
            tooltip="Focus session running"
        else
            text="B $(format_time "$left")"
            class="break"
            tooltip="Break session running"
        fi
    fi

    write_state "$mode" "$start" "$duration" "$paused" "$remaining"
    printf '{"text":"%s","class":"%s","tooltip":"%s"}\n' "$text" "$class" "$tooltip"
}

toggle() {
    read_state
    local now
    now="$(date +%s)"

    sync_mode_if_elapsed "$now"

    if [ "$mode" = "off" ]; then
        switch_to_mode "focus"
        notify "Pomodoro started" "25-minute focus session"
    elif [ "$paused" -eq 1 ]; then
        paused=0
        duration=$remaining
        start=$now
        notify "Pomodoro resumed" "Continuing current session"
    else
        remaining=$((duration - (now - start)))
        if [ "$remaining" -lt 0 ]; then
            remaining=0
        fi
        paused=1
        notify "Pomodoro paused" "Session paused"
    fi

    write_state "$mode" "$start" "$duration" "$paused" "$remaining"
}

next_mode() {
    read_state
    if [ "$mode" = "break" ]; then
        switch_to_mode "focus"
        notify "Focus started" "Manual switch"
    else
        switch_to_mode "break"
        notify "Break started" "Manual switch"
    fi
    write_state "$mode" "$start" "$duration" "$paused" "$remaining"
}

reset() {
    rm -f "$STATE_FILE"
    notify "Pomodoro reset" "Session cleared"
}

case "$cmd" in
    status)
        status
        ;;
    toggle)
        toggle
        ;;
    next)
        next_mode
        ;;
    reset)
        reset
        ;;
    *)
        echo "Usage: $0 {status|toggle|next|reset}" >&2
        exit 1
        ;;
esac
