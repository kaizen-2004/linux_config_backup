#!/usr/bin/env bash
set -euo pipefail

cmd="${1:-status}"

has_cmd() {
    command -v "$1" >/dev/null 2>&1
}

notify() {
    if has_cmd notify-send; then
        notify-send "$@"
    fi
}

status() {
    local missing=()
    local dep

    for dep in cliphist wofi wl-copy; do
        if ! has_cmd "$dep"; then
            missing+=("$dep")
        fi
    done

    if [ "${#missing[@]}" -eq 0 ]; then
        echo '{"text":"","tooltip":"Clipboard history","class":"ready"}'
        return
    fi

    local missing_text
    missing_text="$(printf "%s, " "${missing[@]}")"
    missing_text="${missing_text%, }"
    echo "{\"text\":\"\",\"tooltip\":\"Clipboard unavailable (missing: ${missing_text})\",\"class\":\"missing\"}"
}

pick() {
    if ! has_cmd cliphist || ! has_cmd wofi || ! has_cmd wl-copy; then
        notify "Clipboard" "Install dependencies: cliphist, wofi, wl-clipboard"
        exit 0
    fi

    local choice
    choice="$(cliphist list | wofi --dmenu --prompt 'Clipboard')"

    if [ -z "$choice" ]; then
        exit 0
    fi

    printf '%s\n' "$choice" | cliphist decode | wl-copy
    notify "Clipboard" "Selection copied"
}

watch() {
    if ! has_cmd cliphist || ! has_cmd wl-paste; then
        exit 0
    fi

    if ! pgrep -af "wl-paste --type text --watch cliphist store" >/dev/null 2>&1; then
        nohup wl-paste --type text --watch cliphist store </dev/null >/dev/null 2>&1 &
    fi

    if ! pgrep -af "wl-paste --type image --watch cliphist store" >/dev/null 2>&1; then
        nohup wl-paste --type image --watch cliphist store </dev/null >/dev/null 2>&1 &
    fi
}

case "$cmd" in
    status)
        status
        ;;
    pick)
        pick
        ;;
    watch)
        watch
        ;;
    *)
        echo "Usage: $0 {status|pick|watch}" >&2
        exit 1
        ;;
esac
