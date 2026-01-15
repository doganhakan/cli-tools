#!/bin/bash
XRANDR="/usr/bin/xrandr"

PRIMARY=$("$XRANDR" --query | grep " connected primary" | cut -d" " -f1)
if [ -z "$PRIMARY" ]; then
    PRIMARY=$("$XRANDR" --query | grep "^eDP" | grep " connected" | cut -d" " -f1)
fi

EXTERNALS=$("$XRANDR" --query | grep " connected" | grep -v "^eDP" | cut -d" " -f1)

if [ -z "$EXTERNALS" ]; then
    echo "No external monitor detected"
    #"$XRANDR" --output "$PRIMARY" --auto --primary
    xrandr --auto
    i3-msg restart
    exit 0
fi

# Default position is left
POSITION="${1:-left}"

case "$POSITION" in
    left|right|above|below)
        ;;
    *)
        echo "Usage: $0 [left|right|above|below]"
        echo "Default: left"
        exit 1
        ;;
esac

for EXT in $EXTERNALS; do
    echo "Configuring $EXT to the $POSITION of $PRIMARY"

    RESOLUTION=$("$XRANDR" --query | awk "/$EXT/,/^[^ ]/" | grep -oP '\d+x\d+' | head -1)

    if [ -n "$RESOLUTION" ]; then
        echo "Setting $EXT to $RESOLUTION"
        "$XRANDR" --output "$PRIMARY" --auto --primary \
               --output "$EXT" --mode "$RESOLUTION" --auto --${POSITION}-of "$PRIMARY"
    else
        "$XRANDR" --output "$PRIMARY" --auto --primary \
               --output "$EXT" --auto --${POSITION}-of "$PRIMARY"
    fi
done
i3-msg restart
