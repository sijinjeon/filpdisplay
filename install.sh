#!/bin/bash

set -e

REPO_URL="https://raw.githubusercontent.com/sijinjeon/flipdisplay/main"
PLUGIN_DIR="$HOME/flipdisplay-plugins"
CONFIG_FILE="$HOME/.flipdisplay.conf"

echo ""
echo "🖥  FlipDisplay 설치"
echo "========================="
echo ""

# ─── 1. 의존성 자동 설치 ───

# Homebrew
if ! command -v brew &> /dev/null; then
    echo "📦 Homebrew 설치 중..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/opt/homebrew/bin/brew shellenv)" 2>/dev/null || true
else
    echo "✅ Homebrew"
fi

# displayplacer
if ! command -v displayplacer &> /dev/null; then
    echo "📦 displayplacer 설치 중..."
    brew install displayplacer
else
    echo "✅ displayplacer"
fi

# BetterDisplay
if [ ! -d "/Applications/BetterDisplay.app" ]; then
    echo "📦 BetterDisplay 설치 중..."
    brew install --cask betterdisplay
    echo ""
    echo "⚠️  BetterDisplay를 한 번 실행하여 권한을 허용해주세요."
    echo "   (Pro 라이선스 또는 14일 트라이얼 필요)"
    echo ""
    read -p "   BetterDisplay 설정을 완료했으면 Enter를 눌러주세요..."
else
    echo "✅ BetterDisplay"
fi

# SwiftBar
if [ ! -d "/Applications/SwiftBar.app" ]; then
    echo "📦 SwiftBar 설치 중..."
    brew install --cask swiftbar
else
    echo "✅ SwiftBar"
fi

# ─── 2. 모니터 선택 ───

echo ""
echo "🔍 연결된 모니터 목록:"
echo ""

monitor_idx=0
declare -a monitor_uuids
declare -a monitor_names
declare -a monitor_types
declare -a monitor_resolutions

while IFS= read -r line; do
    if [[ "$line" =~ ^Persistent\ screen\ id:\ (.+)$ ]]; then
        current_uuid="${BASH_REMATCH[1]}"
    fi
    if [[ "$line" =~ Resolution:\ (.+)$ ]]; then
        current_res="${BASH_REMATCH[1]}"
    fi
    if [[ "$line" =~ Type:\ (.+)$ ]]; then
        current_type="${BASH_REMATCH[1]}"
        monitor_idx=$((monitor_idx + 1))
        monitor_uuids[$monitor_idx]="$current_uuid"
        monitor_resolutions[$monitor_idx]="$current_res"
        monitor_types[$monitor_idx]="$current_type"

        monitor_name=$(displayplacer list | grep -B 20 "$current_uuid" | grep -oE '"[^"]+"' | tail -1 | tr -d '"')
        monitor_names[$monitor_idx]="$monitor_name"

        echo "  [$monitor_idx] $monitor_name ($current_res, $current_type)"
    fi
done < <(displayplacer list)

if [ "$monitor_idx" -eq 0 ]; then
    echo "❌ 연결된 모니터를 찾을 수 없습니다."
    exit 1
fi

echo ""
read -p "📋 전환할 서브 모니터 번호 (1-$monitor_idx): " MONITOR_CHOICE

if [ -z "$MONITOR_CHOICE" ] || [ "$MONITOR_CHOICE" -lt 1 ] || [ "$MONITOR_CHOICE" -gt "$monitor_idx" ] 2>/dev/null; then
    echo "❌ 올바른 번호를 입력해주세요."
    exit 1
fi

MONITOR_UUID="${monitor_uuids[$MONITOR_CHOICE]}"
MONITOR_NAME="${monitor_names[$MONITOR_CHOICE]}"

echo "   → $MONITOR_NAME 선택됨"

# ─── 3. 입력 소스 설정 ───

echo ""
echo "📺 서브 모니터의 입력 포트를 설정합니다."
echo ""
echo "   값 참고: HDMI 1=17 | HDMI 2=18 | USB-C=27 | DP 1=15 | DP 2=16"
echo ""
read -p "🔌 서브 Mac이 연결된 포트 (기본값: 17 = HDMI 1): " INPUT_SECONDARY
INPUT_SECONDARY=${INPUT_SECONDARY:-17}

read -p "🔌 메인 Mac이 연결된 포트 (기본값: 27 = USB-C): " INPUT_PRIMARY
INPUT_PRIMARY=${INPUT_PRIMARY:-27}

# ─── 4. 설정 저장 ───

cat > "$CONFIG_FILE" << EOF
MONITOR_NAME="$MONITOR_NAME"
FLIPDISPLAY_UUID="$MONITOR_UUID"
FLIPDISPLAY_INPUT_SECONDARY="$INPUT_SECONDARY"
FLIPDISPLAY_INPUT_PRIMARY="$INPUT_PRIMARY"
EOF

echo ""
echo "✅ 설정 저장: $CONFIG_FILE"

# ─── 5. 스크립트 배포 ───

mkdir -p "$PLUGIN_DIR"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)"

download_or_copy() {
    local filename="$1"
    if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/$filename" ]; then
        cp "$SCRIPT_DIR/$filename" "$PLUGIN_DIR/$filename"
    else
        curl -fsSL "$REPO_URL/$filename" -o "$PLUGIN_DIR/$filename"
    fi
    chmod +x "$PLUGIN_DIR/$filename"
}

download_or_copy "display-switch.1s.sh"
download_or_copy "toggle-display.sh"
download_or_copy "detect-monitor.sh"

echo "✅ 스크립트 설치: $PLUGIN_DIR"

# ─── 6. SwiftBar 플러그인 폴더 자동 지정 ───

defaults write com.ameba.SwiftBar PluginDirectory -string "$PLUGIN_DIR"
echo "✅ SwiftBar 플러그인 폴더 자동 설정됨"

# SwiftBar가 실행 중이면 재시작
if pgrep -x "SwiftBar" > /dev/null; then
    killall SwiftBar 2>/dev/null || true
    sleep 1
fi
open -a SwiftBar
echo "✅ SwiftBar 실행됨"

# ─── 완료 ───

echo ""
echo "🎉 설치 완료! 메뉴바의 🖥 아이콘을 클릭하여 모니터를 전환하세요."
echo ""
echo "   (선택) Raycast 단축키 설정:"
echo "   Raycast → Extensions → Scripts → '$PLUGIN_DIR' 추가"
echo "   → 'Display 전환' 검색 → 단축키 지정"
echo ""
