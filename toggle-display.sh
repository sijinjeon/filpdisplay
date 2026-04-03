#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Display 전환
# @raycast.mode silent
# @raycast.packageName FlipDisplay

BD="/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay"
UUID="${FLIPDISPLAY_UUID}"
STATE_FILE="/tmp/display_mode"

if [ ! -f "$STATE_FILE" ]; then
    echo "primary" > "$STATE_FILE"
fi

MODE=$(cat "$STATE_FILE")

if [ "$MODE" = "primary" ]; then
    $BD set -uuid=$UUID -feature=ddc -vcp=0x60 -value="${FLIPDISPLAY_INPUT_SECONDARY:-17}"
    sleep 1
    $BD set -uuid=$UUID -connected=off
    echo "secondary" > "$STATE_FILE"
else
    $BD set -uuid=$UUID -connected=on
    sleep 1
    $BD set -uuid=$UUID -feature=ddc -vcp=0x60 -value="${FLIPDISPLAY_INPUT_PRIMARY:-27}"
    echo "primary" > "$STATE_FILE"
fi
