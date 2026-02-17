#!/bin/bash
# Check if zoom is active by looking for a marker file
ZOOM_FILE="/tmp/hypr_zoom_active"

if [ -f "$ZOOM_FILE" ]; then
    # Zoom is active - disable it
    rm -f "$ZOOM_FILE"
    hyprctl keyword decoration:blur:size 8
    hyprctl keyword decoration:blur:passes 2
    notify-send "Zoom Disabled" "Screen zoom deactivated" -t 1000
else
    # Zoom is inactive - enable it
    touch "$ZOOM_FILE"
    hyprctl keyword decoration:blur:size 16
    hyprctl keyword decoration:blur:passes 4
    notify-send "Zoom Enabled" "Screen zoom activated" -t 1000
fi
