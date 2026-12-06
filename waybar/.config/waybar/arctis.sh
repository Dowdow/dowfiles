#!/bin/sh
# Arctis headset battery via hid-steelseries-arctis (matched by name, not USB port).
# No dongle -> empty output (module hidden). Headset off -> status "Unknown".
# The driver never reports "Charging": the cable (on this PC) exposes a bootloader device 1038:12ae instead.
# Capacity reads high while on the cable.
SYS=${SYS:-/sys} # overridable for testing

for d in "$SYS"/class/power_supply/steelseries_headset_battery_*; do
    [ -e "$d/status" ] || exit 0
    read -r status < "$d/status"
    read -r cap < "$d/capacity"
    if [ "$cap" -lt 20 ]; then class=low; elif [ "$cap" -lt 50 ]; then class=mid; else class=high; fi
    grep -qx 12ae "$SYS"/bus/usb/devices/*/idProduct 2>/dev/null && bolt=󱐋 || bolt=
    if [ "$status" = Unknown ] && [ -n "$bolt" ]; then
        echo '{"text": "󰋐󱐋", "class": "off-charging"}' # capacity is stale when off
    elif [ "$status" = Unknown ]; then
        echo '{"text": "󰋐", "class": "off"}'
    else
        echo '{"text": "󰋋'"$bolt"' '"$cap"'%", "class": "'"$class"'"}'
    fi
    exit 0
done
