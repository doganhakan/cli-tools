#!/bin/bash

# commons.sh - Shared library for bash scripts
# Source this file in your scripts: source "$(dirname "$0")/../lib/commons.sh"

# ============================================================================
# Colors
# ============================================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;36m'
NC='\033[0m' # No Color

# ============================================================================
# Message Helper Functions
# ============================================================================
msg_info()    { echo -e "${BLUE}$1${NC}"; }
msg_success() { echo -e "${GREEN}$1${NC}"; }
msg_warn()    { echo -e "${YELLOW}$1${NC}"; }
msg_error()   { echo -e "${RED}$1${NC}"; }

# ============================================================================
# Dependency Check
# ============================================================================
check_command() {
    local cmd="$1"
    local package="${2:-$cmd}"
    if ! command -v "$cmd" &> /dev/null; then
        msg_error "Error: $cmd not found. Install $package package."
        exit 1
    fi
}

# ============================================================================
# Clipboard Functions
# ============================================================================
copy_to_clipboard() {
    if command -v xclip >/dev/null 2>&1; then
        echo -n "$1" | xclip -selection clipboard
        msg_success "✓ Copied to clipboard"
        return 0
    else
        msg_warn "Note: xclip not installed. Install with: sudo apt install xclip"
        return 1
    fi
}

# ============================================================================
# Validation Functions
# ============================================================================
validate_mac() {
    local mac="$1"
    if [[ ! "$mac" =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]]; then
        msg_error "Invalid MAC address: $mac"
        exit 1
    fi
}

# ============================================================================
# Script Directory Resolution
# ============================================================================
get_script_dir() {
    echo "$(cd "$(dirname "${BASH_SOURCE[1]}")" && pwd)"
}
