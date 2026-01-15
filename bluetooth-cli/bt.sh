#!/bin/bash

# bt.sh - Bluetooth CLI Manager

set -e

# Source common library
#SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_DIR="$(dirname $([ -L $0 ] && readlink -f $0 || echo $0))"
source "$SCRIPT_DIR/../lib/commons.sh"

# ============================================================================
# ALIASES - Edit this section to add your devices
# ============================================================================
declare -A ALIASES=(
    ["airpods"]="AA:BB:88:99:66:F2"
    ["headphones"]="74:77:86:79:E6:F2"
)

check_deps() {
    check_command "bluetoothctl" "bluez"
}

get_connected_devices() {
    bluetoothctl devices Connected 2>/dev/null
}

select_device() {
    local device_type="$1"  # "Paired" or "" (all devices)
    local devices

    if [[ "$device_type" == "Paired" ]]; then
        devices=$(bluetoothctl devices Paired 2>/dev/null)
    else
        devices=$(bluetoothctl devices 2>/dev/null)
    fi

    if [[ -z "$devices" ]]; then
        msg_error "No devices found" >&2
        exit 1
    fi

    # Display numbered list (to stderr so it shows during command substitution)
    local i=1
    local macs=()
    msg_info "Available devices:" >&2
    while IFS= read -r line; do
        local mac name
        mac=$(echo "$line" | awk '{print $2}')
        name=$(echo "$line" | cut -d' ' -f3-)
        echo "  $i) $name ($mac)" >&2
        macs+=("$mac")
        ((i++))
    done <<< "$devices"

    # Get user selection
    echo -n "Select device [1-$((i-1))]: " >&2
    read -r selection

    if [[ ! "$selection" =~ ^[0-9]+$ ]] || [[ "$selection" -lt 1 ]] || [[ "$selection" -gt $((i-1)) ]]; then
        msg_error "Invalid selection" >&2
        exit 1
    fi

    echo "${macs[$((selection-1))]}"
}

cmd_power() {
    case "$1" in
        on)
            bluetoothctl power on > /dev/null
            msg_success "Bluetooth powered on"
            ;;
        off)
            bluetoothctl power off > /dev/null
            msg_warn "Bluetooth powered off"
            ;;
        *)
            echo "Usage: bt power <on|off>"
            exit 1
            ;;
    esac
}

cmd_scan() {
    local duration="${1:-10}"
    msg_info "Scanning for devices (${duration}s)..."
    bluetoothctl --timeout "$duration" scan on
    msg_success "Scan complete"
    cmd_devices
}

cmd_devices() {
    msg_info "Discovered devices:"
    bluetoothctl devices
}

cmd_paired() {
    msg_info "Paired devices:"
    bluetoothctl devices Paired
}

cmd_connect() {
    local mac="$1"

    if [[ -z "$mac" ]]; then
        mac=$(select_device "Paired")
    else
        validate_mac "$mac"
    fi

    msg_info "Connecting to $mac..."
    if bluetoothctl connect "$mac" | grep -q "successful"; then
        msg_success "Connected to $mac"
    else
        msg_error "Failed to connect to $mac"
        exit 1
    fi
}

cmd_disconnect() {
    local mac="$1"
    [[ -z "$mac" ]] && { msg_info "Usage: bt disconnect <MAC>"; exit 1; }
      validate_mac "$mac"

      msg_info "Disconnecting from $mac..."
      if bluetoothctl disconnect "$mac" | grep -q "successful"; then
          msg_success "Disconnected from $mac"
      else
          msg_error "Failed to disconnect from $mac"
          exit 1
      fi
  }

  cmd_pair() {
    local mac="$1"

    if [[ -z "$mac" ]]; then
        msg_info "Scanning for devices (5s)..."
        bluetoothctl --timeout 5 scan on >&2
        mac=$(select_device "")
    else
        validate_mac "$mac"
    fi

    msg_info "Trusting $mac..."
    bluetoothctl trust "$mac"

    msg_info "Pairing with $mac..."
    bluetoothctl pair "$mac"

    msg_info "Connecting to $mac..."
    if bluetoothctl connect "$mac" | grep -q "successful"; then
        msg_success "Paired and connected to $mac"
    else
        msg_warn "Paired but failed to connect to $mac"
    fi
}

cmd_remove() {
    local mac="$1"
    [[ -z "$mac" ]] && { echo "Usage: bt remove <MAC>"; exit 1; }
    validate_mac "$mac"

    msg_warn "Removing $mac..."
    bluetoothctl remove "$mac" > /dev/null
    msg_success "Device removed"
}

cmd_trust() {
    local mac="$1"
    [[ -z "$mac" ]] && { echo "Usage: bt trust <MAC>"; exit 1; }
    validate_mac "$mac"

    bluetoothctl trust "$mac" > /dev/null
    msg_success "Device $mac trusted"
}

cmd_info() {
    local mac="$1"
    [[ -z "$mac" ]] && { echo "Usage: bt info <MAC>"; exit 1; }
    validate_mac "$mac"

    bluetoothctl info "$mac"
}

cmd_status() {
    msg_info "Bluetooth Adapter:"
    bluetoothctl show | grep -E "(Controller|Name|Powered|Discoverable|Pairable)" | sed 's/^/  /'
    echo
    msg_info "Connected devices:"
    local connected
    connected=$(get_connected_devices)
    if [[ -n "$connected" ]]; then
        echo "$connected" | sed 's/^/  /'
    else
        echo "  None"
    fi
}

cmd_aliases() {
    msg_info "Aliases:"
    if [[ ${#ALIASES[@]} -eq 0 ]]; then
        echo "  No aliases defined. Edit the script to add devices."
    else
        for name in "${!ALIASES[@]}"; do
            echo "  $name = ${ALIASES[$name]}"
        done
    fi
}

cmd_switch() {
    local name="$1"
    local mac

    if [[ -z "$name" ]]; then
        if [[ ${#ALIASES[@]} -eq 0 ]]; then
            msg_error "No aliases defined. Edit the script to add devices."
            exit 1
        fi

        # Display numbered list of aliases
        local i=1
        local names=()
        msg_info "Available aliases:"
        for alias_name in "${!ALIASES[@]}"; do
            echo "  $i) $alias_name (${ALIASES[$alias_name]})"
            names+=("$alias_name")
            ((i++))
        done

        echo -n "Select alias [1-$((i-1))]: "
        read -r selection

        if [[ ! "$selection" =~ ^[0-9]+$ ]] || [[ "$selection" -lt 1 ]] || [[ "$selection" -gt $((i-1)) ]]; then
            msg_error "Invalid selection"
            exit 1
        fi

        name="${names[$((selection-1))]}"
        mac="${ALIASES[$name]}"
    else
        mac="${ALIASES[$name]}"
        if [[ -z "$mac" ]]; then
            msg_error "Unknown alias: $name"
            exit 1
        fi
    fi

    # Disconnect all currently connected devices
    msg_info "Disconnecting current devices..."
    while IFS= read -r line; do
        local device_mac
        device_mac=$(echo "$line" | awk '{print $2}')
        if [[ -n "$device_mac" ]]; then
            bluetoothctl disconnect "$device_mac" &> /dev/null || true
        fi
    done <<< "$(get_connected_devices)"

    # Connect to the new device
    msg_info "Connecting to $name ($mac)..."
    if bluetoothctl connect "$mac" | grep -q "successful"; then
        msg_success "Switched to $name"
    else
        msg_error "Failed to connect to $name"
        exit 1
    fi
}

cmd_alias_connect() {
    local name="$1"
    local mac="${ALIASES[$name]}"

    if [[ -z "$mac" ]]; then
        msg_error "Unknown command or alias: $name"
        msg_info "Use 'bt help' for available commands"
        exit 1
    fi

    msg_info "Connecting to $name ($mac)..."
    if bluetoothctl connect "$mac" | grep -q "successful"; then
        msg_success "Connected to $name"
    else
        msg_error "Failed to connect to $name"
        exit 1
    fi
}

cmd_help() {
    cat << 'EOF'
bt - Bluetooth CLI Manager

Usage: bt <command> [args]

Commands:
  power <on|off>     Turn Bluetooth adapter on/off
  scan [seconds]     Scan for devices (default: 10s)
  devices            List discovered devices
  paired             List paired devices
  connect [MAC]      Connect to device (interactive if no MAC)
  disconnect <MAC>   Disconnect from device
  pair [MAC]         Pair with device (interactive if no MAC)
  remove <MAC>       Remove/unpair device
  trust <MAC>        Trust device for auto-connect
  info <MAC>         Show device info
  status             Show adapter status and connected devices
  aliases            List aliases
  switch [name]      Disconnect current, connect to alias (interactive if no name)
  <name>             Connect to alias by name
  help               Show this help

Examples:
  bt power on
  bt scan 15
  bt connect AA:BB:CC:DD:EE:FF
  bt headphones
  bt switch speaker
EOF
}

check_deps

case "${1:-help}" in
    power)      cmd_power "$2" ;;
    scan)       cmd_scan "$2" ;;
    devices)    cmd_devices ;;
    paired)     cmd_paired ;;
    connect)    cmd_connect "$2" ;;
    disconnect) cmd_disconnect "$2" ;;
    pair)       cmd_pair "$2" ;;
    remove)     cmd_remove "$2" ;;
    trust)      cmd_trust "$2" ;;
    info)       cmd_info "$2" ;;
    status)     cmd_status ;;
    aliases)    cmd_aliases ;;
    switch)     cmd_switch "$2" ;;
    help)       cmd_help ;;
    *)          cmd_alias_connect "$1" ;;
esac
