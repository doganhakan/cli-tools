#!/bin/bash
# Get the user running X session
XUSER=$(who | grep '(:0)' | awk '{print $1}' | head -n1)

# If no user found, try alternative method
if [ -z "$XUSER" ]; then
    XUSER=$(ps aux | grep -E 'i3|X.*:0' | grep -v grep | awk '{print $1}' | head -n1)
fi

# Set X11 environment variables
export DISPLAY=:0
export XAUTHORITY="/home/${XUSER}/.Xauthority"

# Run xrandr command as the X session owner
su "$XUSER" -c '/usr/local/bin/sm'
