#!/bin/sh
#
# powerOn.sh - Power on a second PC via a relay on NCT5104D GPIO 15
#
# Hardware:
#   * APU1D4 (Debian) with the gpio-nct5104d.ko driver loaded (see README_driver.md)
#   * GPIO pin 15 drives a relay; the relay switch is wired to the
#     power button (PWR_SW) of the target PC.
#
# An ATX power button is a *momentary* switch: the PSU toggles its power
# state when the button circuit closes briefly. So this script pulses the
# relay: energize -> hold for PULSE_MS ms -> de-energize.
#
# POSIX sh (runs under /bin/sh, e.g. dash on Debian) - no bash required.
#
# Usage:
#   sudo ./powerOn.sh
#
# Note: if the target PC is already on, the same pulse toggles it *off*.

set -eu

# --- configuration -----------------------------------------------------------
GPIO_PIN=15          # NCT5104D GPIO number (adjust if your wiring differs)
PULSE_MS=500         # How long the relay closes (ms). 500 ms is a safe
                     # middle ground: long enough for most PSUs to
                     # register a press, short enough to count as a
                     # "momentary" button press (not a forced shutdown).
RELAY_ON=1           # GPIO value that energizes the relay (closes the
RELAY_OFF=0          # switch). Swap to 0 / 1 if your relay is wired
                     # such that a LOW pin closes the circuit.

GPIO_DIR="/sys/class/gpio/gpio${GPIO_PIN}"
SYSFS_EXPORT="/sys/class/gpio/export"

# --- sanity checks -----------------------------------------------------------
if [ "$(id -u)" -ne 0 ]; then
    echo "ERROR: must be run as root (writes to /sys/class/gpio)." >&2
    exit 1
fi

if [ ! -f "$SYSFS_EXPORT" ]; then
    echo "ERROR: $SYSFS_EXPORT not found." >&2
    echo "       Is the gpio-nct5104d driver loaded? Check: lsmod | grep nct5104d" >&2
    exit 1
fi

# --- GPIO setup ----------------------------------------------------------------
# Export the pin (creates /sys/class/gpio/gpioN). If it is already exported
# the kernel prints a warning but we guard against the non-zero exit.
if [ ! -d "$GPIO_DIR" ]; then
    echo "$GPIO_PIN" > "$SYSFS_EXPORT" 2>/dev/null || true
    sleep 0.2
fi

if [ ! -d "$GPIO_DIR" ]; then
    echo "ERROR: GPIO $GPIO_PIN could not be exported." >&2
    echo "       Is the gpio-nct5104d driver loaded and is pin $GPIO_PIN valid?" >&2
    exit 1
fi

# Configure the pin as an output
echo "out" > "$GPIO_DIR/direction"

# Make sure the relay starts de-energized (switch open)
echo "$RELAY_OFF" > "$GPIO_DIR/value"
sleep 0.05

# --- the pulse: close the power button circuit, hold, open it again ------------
PULSE_S=$(awk -v ms="$PULSE_MS" 'BEGIN {printf "%.3f", ms / 1000}')

echo "$RELAY_ON" > "$GPIO_DIR/value"
sleep "$PULSE_S"
echo "$RELAY_OFF" > "$GPIO_DIR/value"

echo "Pulsed GPIO $GPIO_PIN for $PULSE_MS ms - power button press sent."
