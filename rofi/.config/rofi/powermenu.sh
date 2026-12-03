#!/bin/sh

entries=" Lock
 Logout
 Suspend
 Reboot
 Poweroff"

chosen=$(echo "$entries" | rofi -dmenu -i -p "Power Menu :")

case "$chosen" in
    *Poweroff) systemctl poweroff ;;
    *Reboot) systemctl reboot ;;
    *Suspend) systemctl suspend ;;
    *Lock) if [ -n "$NIRI_SOCKET" ]; then loginctl lock-session; else hyprlock; fi ;;
    *Logout) if [ -n "$NIRI_SOCKET" ]; then niri msg action quit --skip-confirmation; else hyprctl dispatch exit; fi ;;
    *) exit 1 ;;
esac
