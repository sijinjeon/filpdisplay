#!/bin/bash

echo ""
echo "🖥  FlipDisplay Installer"
echo "========================="
echo ""

# Homebrew 확인
if ! command -v brew &> /dev/null; then
    echo "📦 Homebrew 설치 중..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    echo "✅ Homebrew 확인됨"
fi

# displayplacer 설치
if ! command -v displayplacer &> /dev/null; then
    echo "📦 displayplacer 설치 중..."
    brew install displayplacer
else
    echo "✅ displayplacer 확인됨"
fi

# BetterDisplay 확인
if [ ! -d "/Applications/BetterDisplay.app" ]; then
    echo ""
    echo "⚠️  BetterDisplay가 설치되어 있지 않습니다."
    echo "👉 https://betterdisplay.pro 에서 설치 후 다시 실행해주세요."
    echo "   (Pro 라이선스 또는 14일 트라이얼 필요)"
    exit 1
else
    echo "✅ BetterDisplay 확인됨"
fi

# SwiftBar 설치
if [ ! -d "/Applications/SwiftBar.app" ]; then
    echo "📦 SwiftBar 설치 중..."
    brew install --cask swiftbar
else
    echo "✅ SwiftBar 확인됨"
fi

echo ""
echo "🔍 연결된 모니터 목록:"
echo ""
displayplacer list | grep -E "Persistent screen id|Type|Resolution|Origin"
echo ""

# UUID 입력
echo "👆 위 목록에서 전환할 서브 모니터의 Persistent screen id를 복사해주세요."
echo ""
read -p "📋 서브 모니터 UUID 입력: " MONITOR_UUID

if [ -z "$MONITOR_UUID" ]; then
    echo "❌ UUID가 입력되지 않았습니다."
    exit 1
fi

# 입력 소스 설정
echo ""
echo "📺 입력 소스 번호 설정"
echo "   일반적인 값: HDMI 1 = 17, HDMI 2 = 18, USB-C = 27, DisplayPort = 15"
echo ""
read -p "🔌 Secondary Mac 입력 소스 번호 (기본값: 17 HDMI 1): " INPUT_SECONDARY
INPUT_SECONDARY=${INPUT_SECONDARY:-17}

read -p "🔌 Primary Mac 입력 소스 번호 (기본값: 27 USB-C): " INPUT_PRIMARY
INPUT_PRIMARY=${INPUT_PRIMARY:-27}

# 플러그인 폴더 생성
PLUGIN_DIR="$HOME/flipdisplay-plugins"
mkdir -p "$PLUGIN_DIR"

# 스크립트 복사 및 UUID 치환
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

sed -e "s|\${FLIPDISPLAY_UUID}|$MONITOR_UUID|g" \
    -e "s|\${FLIPDISPLAY_INPUT_SECONDARY:-17}|$INPUT_SECONDARY|g" \
    -e "s|\${FLIPDISPLAY_INPUT_PRIMARY:-27}|$INPUT_PRIMARY|g" \
    "$SCRIPT_DIR/display-switch.1s.sh" > "$PLUGIN_DIR/display-switch.1s.sh"

sed -e "s|\${FLIPDISPLAY_UUID}|$MONITOR_UUID|g" \
    -e "s|\${FLIPDISPLAY_INPUT_SECONDARY:-17}|$INPUT_SECONDARY|g" \
    -e "s|\${FLIPDISPLAY_INPUT_PRIMARY:-27}|$INPUT_PRIMARY|g" \
    "$SCRIPT_DIR/toggle-display.sh" > "$PLUGIN_DIR/toggle-display.sh"

chmod +x "$PLUGIN_DIR/display-switch.1s.sh"
chmod +x "$PLUGIN_DIR/toggle-display.sh"

echo ""
echo "✅ 스크립트 설치 완료: $PLUGIN_DIR"
echo ""
echo "📌 다음 단계:"
echo ""
echo "  1. SwiftBar 실행 → 플러그인 폴더를 '$PLUGIN_DIR' 로 지정"
echo "  2. Raycast → Settings → Extensions → Scripts → Add Directories → '$PLUGIN_DIR' 추가"
echo "  3. Raycast에서 'Display 전환' 검색 후 단축키 지정"
echo ""
echo "🎉 FlipDisplay 설치 완료!"
