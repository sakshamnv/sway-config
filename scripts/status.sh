#!/bin/bash

while true; do
    # Brightness
    bri=$(brightnessctl -m 2>/dev/null | cut -d',' -f4 || echo "N/A")

    # Battery
    bat_dir=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1)
    if [ -n "$bat_dir" ]; then
        bat=$(cat "$bat_dir/capacity" 2>/dev/null)
        stat=$(cat "$bat_dir/status" 2>/dev/null)
        bat_str="BATTERY=${bat}% (${stat})"
    else
        bat_str="BAT N/A"
    fi

    # Network
    if command -v nmcli &>/dev/null; then
        net_state=$(nmcli -t -f TYPE,STATE dev | grep -E 'ethernet|wifi' | grep ':connected' | head -n1 | cut -d':' -f1)
        if [ "$net_state" = "wifi" ]; then
            net_str="WIFI"
        elif [ "$net_state" = "ethernet" ]; then
            net_str="ETHERNET"
        else
            net_str="NET DOWN"
        fi
    else
        net_str="NET"
    fi

    # Bluetooth
    bt_str=""
    if command -v bluetoothctl &>/dev/null && bluetoothctl show 2>/dev/null | grep -q "Powered: yes"; then
        bt_str="BT-ON "
    fi

    # Airplane Mode
    air_str=""
    if command -v rfkill &>/dev/null && rfkill list all 2>/dev/null | grep -q "Soft blocked: yes"; then
        air_str="AIRPLANE MODE "
    fi

    # Storage
    disk_free=$(df -h / | awk 'NR==2 {print $4}')

    echo "BRI ${bri}  ${net_str}  ${air_str}${bt_str}${bat_str}  DISK ${disk_free}  $(date +'%Y-%m-%d %H:%M:%S') "
    sleep 1
done
