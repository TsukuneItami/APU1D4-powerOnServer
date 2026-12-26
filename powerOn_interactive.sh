#!/bin/sh
# powerOn_interactive.sh - Interactively power on a PC via relay on GPIO 14

set -eu

# --- Prompt for relay logic ---
echo "Select relay logic (active LOW or HIGH):"
echo "1) LOW (default)"
echo "2) HIGH"
read -r -p "Enter choice [1-2]: " RELAY_LOGIC_CHOICE
case "$RELAY_LOGIC_CHOICE" in
    2)
        RELAY_ON=1
        RELAY_OFF=0
        ;;
    *)
        RELAY_ON=0
        RELAY_OFF=1
        ;;
esac

# --- Prompt for pulse duration ---
echo "Select pulse duration (ms):"
echo "1) 500"
echo "2) 1000 (default)"
echo "3) 5000"
echo "4) Other"
read -r -p "Enter choice [1-4]: " PULSE_CHOICE
case "$PULSE_CHOICE" in
    1) PULSE_MS=500 ;;
    3) PULSE_MS=5000 ;;
    4)
        read -r -p "Enter custom duration (ms): " PULSE_MS
        ;;
    *)
        PULSE_MS=1000
        ;;
esac

# --- Prompt for GPIO pin number ---
echo "Select GPIO pin number to use:"
echo "1) 14 (default)"
echo "2) 15"
echo "3) 16"
echo "4) Other"
read -r -p "Enter choice [1-4]: " GPIO_PIN_CHOICE
case "$GPIO_PIN_CHOICE" in
    2)
        GPIO_PIN=15
        ;;
    3)
        GPIO_PIN=16
        ;;
    4)
        read -r -p "Enter custom GPIO pin number: " GPIO_PIN
        ;;
    *)
        GPIO_PIN=14
        ;;
esac
GPIO_DIR="/sys/class/gpio/gpio${GPIO_PIN}"
SYSFS_EXPORT="/sys/class/gpio/export"

if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: must be run as root (writes to /sys/class/gpio)." >&2
    exit 1
fi

# Export GPIO if not already exported
if [ ! -d "$GPIO_DIR" ]; then
    echo "$GPIO_PIN" > "$SYSFS_EXPORT"
    sleep 0.1
fi

# Set as output
echo "out" > "$GPIO_DIR/direction"

# Pulse relay
echo "$RELAY_ON" > "$GPIO_DIR/value"
sleep $(awk "BEGIN {print $PULSE_MS/1000}")
echo "$RELAY_OFF" > "$GPIO_DIR/value"

echo "Pulse complete (GPIO $GPIO_PIN, $PULSE_MS ms, relay logic: $( [ "$RELAY_ON" -eq 1 ] && echo "HIGH" || echo "LOW" ))"
