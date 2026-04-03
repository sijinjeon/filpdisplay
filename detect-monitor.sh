#!/bin/bash

# 공유 모니터의 UUID를 자동으로 감지하는 스크립트
# 설치 시 선택한 모니터 이름을 기반으로 UUID를 찾습니다.

CONFIG_FILE="$HOME/.flipdisplay.conf"

detect_uuid() {
    if [ ! -f "$CONFIG_FILE" ]; then
        echo ""
        return 1
    fi

    source "$CONFIG_FILE"

    if [ -z "$MONITOR_NAME" ]; then
        echo "${FLIPDISPLAY_UUID:-}"
        return 0
    fi

    # displayplacer로 현재 연결된 모니터에서 이름으로 UUID 검색
    if command -v displayplacer &> /dev/null; then
        local found_uuid=""
        local current_id=""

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
            return 0
        fi
    fi

    # 자동 감지 실패 시 설정 파일의 UUID 사용
    echo "${FLIPDISPLAY_UUID:-}"
    return 0
}

# 직접 실행 시 결과 출력
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    uuid=$(detect_uuid)
    if [ -n "$uuid" ]; then
        echo "$uuid"
    else
        echo "❌ 모니터를 찾을 수 없습니다. ~/.flipdisplay.conf 를 확인해주세요." >&2
        exit 1
    fi
fi
