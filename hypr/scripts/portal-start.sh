#!/bin/bash

sleep 2

# Kill any existing portals
killall xdg-desktop-portal-hyprland 2>/dev/null
killall xdg-desktop-portal 2>/dev/null
killall xdg-desktop-portal-wlr 2>/dev/null

sleep 1

# Start portals in correct order
/usr/lib/xdg-desktop-portal-hyprland &
sleep 2
/usr/lib/xdg-desktop-portal &