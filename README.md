# APU1D4 Power-On Server

Power on (or off) a second PC from an APU1D4 over its NCT5104D GPIO header.

## Hardware

- APU1D4 (Debian) with the `gpio-nct5104d` kernel driver (see [README_driver.md](README_driver.md))
- Relay driven by **GPIO 15**, with its switch contacts wired to the
  **PWR_SW** (power button) pins of the target PC's front-panel header

The ATX power button is a momentary switch: the PSU toggles its power
state when the button circuit closes briefly. The script therefore *pulses*
the relay (close for 500 ms, then open) instead of holding it.

## 1. Install the driver (one-time)

```sh
apt-get install -y linux-headers-$(uname -r) build-essential make git
# clone the driver repo, then on the APU1D4:
make
sudo insmod gpio-nct5104d.ko
```

To load the driver automatically at boot, add `gpio-nct5104d` to
`/etc/modules` (and copy `gpio-nct5104d.ko` somewhere stable, e.g.
`/lib/modules/$(uname -r)/extra/`, then run `depmod -a`).

## 2. Power on the PC

```sh
sudo ./powerOn.sh
```

(No Bash needed - the script is plain POSIX sh.)

This exports GPIO 15, configures it as output, closes the relay for
500 ms and opens it again.

> **Heads-up:** a pulse on the power button *toggles* power. If the target
> PC is already on, the same pulse will turn it off. If you only want
> "power on" behavior, query the PC first (e.g. IPMI, a serial console, or
> ping) and skip the pulse when it is already up.

Relay logic and pulse duration are configurable at the top of
`powerOn.sh` (`GPIO_PIN`, `PULSE_MS`, `RELAY_ON`/`RELAY_OFF`). If your
relay closes the circuit on a **LOW** signal, swap `RELAY_ON` and
`RELAY_OFF`.

## Optional: automatic power-on

Add a systemd timer to run the script on a schedule, or an `ondemand`-style
unit:

```ini
# /etc/systemd/system/poweron.service
[Unit]
Description=Pulse power button of remote PC via GPIO 15
After=multi-user.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/powerOn.sh
```

```ini
# /etc/systemd/system/poweron.timer
[Unit]
Description=Power-on check timer

[Timer]
OnCalendar=*:0/5
Persistent=true

[Install]
WantedBy=timers.target
```

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now poweron.timer
```

## Troubleshooting

| Symptom | Likely cause / fix |
|---|---|
| `ERROR: /sys/class/gpio/export not found` | Driver not loaded: `lsmod \| grep nct5104d`, then `sudo insmod gpio-nct5104d.ko` |
| `export: device or resource busy` | Pin already in use by something else; unexport it first: `echo 15 > /sys/class/gpio/unexport` |
| PC never powers on | Wrong relay polarity (`RELAY_ON=0`), pulse too short (`PULSE_MS=1000`), or relay not actually wired to PWR_SW |
| PC powers on, then off after a few seconds | Relay stays closed → long-press shutdown. Lower `PULSE_MS` (e.g. 300) |
