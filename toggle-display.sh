#!/bin/bash

# @raycast.schemaVersion 1
# @raycast.title Display 전환
# @raycast.mode silent
# @raycast.packageName FlipDisplay

BD="/Applications/BetterDisplay.app/Contents/MacOS/BetterDisplay"
CONFIG_FILE="$HOME/.flipdisplay.conf"
STATE_FILE="/tmp/display_mode"

# 설정 파일 로드
if [ -f "$CONFIG_FILE" ]; then
    source "$CONFIG_FILE"
fi

# UUID 자동 감지: 설정 파일에 모니터 이름이 있으면 이름으로 검색
get_uuid() {
    if [ -n "$MONITOR_NAME" ] && command -v displayplacer &> /dev/null; then
        local found_uuid="" current_id=""
        while IFS= read -r line; do
            if [[ "$line" =~ ^Persistent\ screen\ id:\ (.+)$ ]]; then
                current_id="${BASH_REMATCH[1]}"
            fi
            if [[ "$line" == *"$MONITOR_NAME"* ]] && [ -n "$current_id" ]; then
                found_uuid="$current_id"
                break
            fi
        done < <(displayplacer list)
        if [ -n "$found_uuid" ]; then
            echo "$found_uuid"
            return
        fi
    fi
    echo "${FLIPDISPLAY_UUID:-}"
}

UUID=$(get_uuid)
INPUT_SECONDARY="${FLIPDISPLAY_INPUT_SECONDARY:-17}"
INPUT_PRIMARY="${FLIPDISPLAY_INPUT_PRIMARY:-27}"

if [ -z "$UUID" ]; then
    echo "❌ 모니터를 찾을 수 없습니다. ~/.flipdisplay.conf 를 확인해주세요."
    exit 1
fi

if [ ! -f "$STATE_FILE" ]; then
    echo "primary" > "$STATE_FILE"
fi

MODE=$(cat "$STATE_FILE")

if [ "$MODE" = "primary" ]; then
    $BD set -uuid=$UUID -feature=ddc -vcp=0x60 -value="$INPUT_SECONDARY"
    sleep 1
    $BD set -uuid=$UUID -connected=off
    echo "secondary" > "$STATE_FILE"
else
    $BD set -uuid=$UUID -connected=on
    sleep 1
    $BD set -uuid=$UUID -feature=ddc -vcp=0x60 -value="$INPUT_PRIMARY"
    echo "primary" > "$STATE_FILE"
fi
