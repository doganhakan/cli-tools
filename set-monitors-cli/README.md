# sm - Monitor Configuration Script

Automatically configure external monitors with xrandr on Linux. Detects and positions external displays relative to your primary (laptop) display.

## Requirements

- `xrandr` (X Resize and Rotate extension)
- `i3wm` (optional, for i3-msg restart)
- Root access for udev installation

## Installation

Create a symlink for easy access:

```bash
sudo ln -s "$(pwd)/sm.sh" /usr/local/bin/sm
sudo chmod +x /usr/local/bin/sm
```

Or copy the script:

```bash
sudo cp sm.sh /usr/local/bin/sm
sudo chmod +x /usr/local/bin/sm
```

## Usage

```bash
sm [position]
```

### Commands

| Command | Description |
|---------|-------------|
| `sm` or `sm left` | Place external monitor to the left (default) |
| `sm right` | Place external monitor to the right |
| `sm above` | Place external monitor above |
| `sm below` | Place external monitor below |

## Configuration

### i3wm Integration

Add these keybindings to `~/.config/i3/config`:

```
bindsym $mod+Shift+m exec /usr/local/bin/sm left
bindsym $mod+Shift+n exec /usr/local/bin/sm right
```

### Automatic Monitor Detection with udev

The `udev-wrapper.sh` script enables automatic monitor configuration when you plug in or unplug external displays.

**Setup Instructions:**

1. Install the wrapper script:
   ```bash
   sudo cp udev-wrapper.sh /usr/local/bin/udev-monitor-wrapper
   sudo chmod +x /usr/local/bin/udev-monitor-wrapper
   ```

2. Create udev rule at `/etc/udev/rules.d/95-monitor-hotplug.rules`:
   ```
   ACTION=="change", SUBSYSTEM=="drm", RUN+="/usr/local/bin/udev-monitor-wrapper"
   ```

3. Reload udev rules:
   ```bash
   sudo udevadm control --reload-rules
   sudo udevadm trigger
   ```

**How It Works:**

- **sm.sh**: Main script that configures monitors using xrandr
- **udev-wrapper.sh**: Wrapper script that runs as root via udev, detects the X session user, and executes sm.sh with proper permissions and environment variables

The wrapper is necessary because udev rules run as root without access to the user's X session. The wrapper:
1. Detects which user is running the X session
2. Sets proper `DISPLAY` and `XAUTHORITY` environment variables
3. Executes `sm.sh` as the correct user

**Troubleshooting:**

Check udev rule execution:
```bash
sudo journalctl -f | grep -i drm
```

Test the wrapper manually:
```bash
sudo /usr/local/bin/udev-monitor-wrapper
```

View xrandr output:
```bash
xrandr --query
```

