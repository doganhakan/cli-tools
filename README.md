# Bash Utilities

Collection of CLI tools built over the years. Now well-documented and ready to share, 
thanks to GitHub Copilot

## Structure

```
.
├── lib/
│   └── commons.sh              # Shared library (colors, helpers, validation)
├── bluetooth-cli/
│   └── bt.sh                   # Bluetooth manager
├── cheat-sheet-cli/
│   └── cheat.sh                # Personal cheat sheet manager
└── set-monitors-cli/
    ├── sm.sh                   # Monitor configuration
    └── udev-wrapper.sh         # Udev integration
```

## Shared Library (lib/commons.sh)

The shared library provides:
- **Colors**: RED, GREEN, YELLOW, BLUE, NC
- **Message helpers**: `msg_info()`, `msg_success()`, `msg_warn()`, `msg_error()`
- **Dependency checking**: `check_command()`
- **Clipboard functions**: `copy_to_clipboard()`
- **Validation**: `validate_mac()`
- **Utilities**: `get_script_dir()`

### Usage in Scripts

```bash
#!/bin/bash
# Source the common library
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/../lib/commons.sh"

# Now use the functions
msg_info "Starting process..."
check_command "git"
msg_success "Done!"
```

## Tools

### bluetooth-cli (bt.sh)
Bluetooth device manager with aliases and interactive menus.

### cheat-sheet-cli (cheat.sh)
YAML-based personal cheat sheet with search and clipboard support.

### set-monitors-cli (sm.sh)
External monitor configuration. Works nicely with dwm and i3.

## Installation

Clone and symlink to your PATH:

```bash
git clone https://github.com/yourusername/bash-utils.git
cd bash-utils
ln -s $(pwd)/bluetooth-cli/bt.sh /usr/local/bin/bt
ln -s $(pwd)/cheat-sheet-cli/cheat.sh /usr/local/bin/cheat
ln -s $(pwd)/set-monitors-cli/sm.sh /usr/local/bin/sm
```

## Contributing

When adding new scripts:
1. Use the shared `lib/commons.sh` for common functionality
2. Source it: `source "$SCRIPT_DIR/../lib/commons.sh"`
3. Reuse existing functions instead of duplicating code
