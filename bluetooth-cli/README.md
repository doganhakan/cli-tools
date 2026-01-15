# bt - Bluetooth CLI Manager

A simple Bash script for managing Bluetooth devices from the command line.

## Requirements

- `bluez` / `bluez-utils` (provides `bluetoothctl`)

## Installation

```bash
# Make executable
chmod +x bt.sh

# Optional: symlink to PATH
sudo ln -s $(pwd)/bt.sh /usr/local/bin/bt
```

## Usage

```bash
bt <command> [args]
```

### Commands

| Command | Description |
|---------|-------------|
| `power <on\|off>` | Turn Bluetooth adapter on/off |
| `scan [seconds]` | Scan for devices (default: 10s) |
| `devices` | List discovered devices |
| `paired` | List paired devices |
| `connect [MAC]` | Connect to device (interactive if no MAC) |
| `disconnect <MAC>` | Disconnect from device |
| `pair [MAC]` | Pair with device. Actually trusts - pairs - connects(interactive if no MAC) |
| `remove <MAC>` | Remove/unpair device |
| `trust <MAC>` | Trust device for auto-connect |
| `info <MAC>` | Show device info |
| `status` | Show adapter status and connected devices |
| `aliases` | List aliases |
| `switch [name]` | Disconnect current, connect to alias (interactive if no name) |
| `<name>` | Connect to alias by name |
| `help` | Show help |

### Examples

```bash
bt pair #Interactive: scans and list available devices
#Switch devices
bt connect #Interactive: list paired devices

```

## Configuration

### Aliases

Edit the `ALIASES` array at the top of `bt.sh` to create device shortcuts:

**Note:** Device must be paired before creating an alias.

```bash
declare -A ALIASES=(
    ["headphones"]="AA:BB:CC:DD:EE:FF"
    ["speaker"]="11:22:33:44:55:66"
)
```

Or add aliases using `sed`:
```bash
sed -i '14i\    ["mydevice"]="11:22:33:44:55:66"' bt.sh
```

Then connect by name:
```bash
bt mydevice              # Connect to mydevice
bt switch speaker        # Disconnect current, connect to speaker
```
