#!/bin/sh
# check_pc_power.sh - Check if PC is powered on via ping

read -r -p "Enter PC IP address to check: " PC_IP
PING_COUNT=2

if ping -c $PING_COUNT "$PC_IP" > /dev/null 2>&1; then
    echo "PC at $PC_IP is ON (responding to ping)."
else
    echo "PC at $PC_IP is OFF (no ping response)."
fi
