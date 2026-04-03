# FlipDisplay

**메인 Mac의 서브 모니터를, 클릭 한 번으로 서브 Mac 전용 모니터로 전환합니다.**

두 대의 Mac과 두 대의 모니터를 사용하는 환경에서, 메인 모니터는 항상 메인 Mac에 연결된 채로 두고 **서브 모니터만** 메인 Mac의 확장 디스플레이 또는 서브 Mac의 전용 디스플레이로 전환합니다. 메뉴바 클릭이나 단축키 하나로 입력 소스 전환과 디스플레이 연결/해제가 자동으로 처리됩니다.

---

## 사용 환경

```
┌─────────────────┐    ┌─────────────────┐
│   메인 모니터    │    │   서브 모니터    │  ← 이 모니터만 전환
│                 │    │                 │
│   항상 메인 Mac  │    │  메인 Mac 확장   │  ← 🖥 Primary 모드
│   에 연결       │    │  또는            │
│                 │    │  서브 Mac 전용   │  ← 💻 Secondary 모드
└────────┬────────┘    └───────┬─┬───────┘
         │                     │ │
    ┌────┴────┐           ┌────┘ └────┐
    │ 메인 Mac │           │           │
    │(Mac Studio)         │     ┌─────┴─────┐
    │         ├───────────┘     │  서브 Mac   │
    └─────────┘                 │ (Mac mini)  │
                                └─────────────┘
```

---

## 동작 방식

```
메뉴바: 🖥 Primary  →  클릭  →  💻 Secondary
메뉴바: 💻 Secondary  →  클릭  →  🖥 Primary
```

Raycast 단축키로도 전환할 수 있습니다.

### Primary → Secondary 전환 (서브 모니터를 서브 Mac으로)

1. DDC 명령으로 서브 모니터의 입력 소스를 서브 Mac 쪽으로 변경 (예: USB-C → HDMI)
2. 메인 Mac에서 서브 모니터를 연결 해제하여 마우스가 빈 화면으로 넘어가는 것을 방지

### Secondary → Primary 전환 (서브 모니터를 메인 Mac으로)

1. 메인 Mac에서 서브 모니터를 다시 연결
2. DDC 명령으로 입력 소스를 메인 Mac 쪽으로 복원 (예: HDMI → USB-C)

---

## 주요 특징

- **메인 모니터 영향 없음** — 서브 모니터만 전환하므로 메인 Mac의 작업 환경이 유지됩니다
- **모니터 UUID 자동 감지** — 컴퓨터를 초기화하거나 macOS를 재설치해도 모니터 이름으로 UUID를 자동으로 찾아줍니다
- **설정 파일 기반** — `~/.flipdisplay.conf`에 설정이 저장되어 관리가 편리합니다
- **간편한 설치** — 대화형 인스톨러로 모니터 선택부터 입력 소스 설정까지 안내합니다

---

## 필요 도구

### 필수

| 도구 | 용도 | 비용 |
|---|---|---|
| [Homebrew](https://brew.sh) | 패키지 매니저 (아래 도구 설치에 필요) | 무료 |
| [BetterDisplay](https://betterdisplay.pro) | 디스플레이 연결/해제 + DDC 입력 전환 | 무료 체험 / $21.99 Pro |
| [SwiftBar](https://swiftbar.app) | 메뉴바 토글 UI | 무료 |
| [displayplacer](https://github.com/jakehilborn/displayplacer) | 모니터 UUID 자동 감지 | 무료 |

> **참고:** BetterDisplay **Pro 라이선스**(또는 활성 체험판)가 디스플레이 연결/해제 기능에 필요합니다.

### 선택

| 도구 | 용도 | 비용 |
|---|---|---|
| [Raycast](https://raycast.com) | 단축키로 전환 | 무료 |

---

## 설치

터미널에 아래 한 줄을 붙여넣으면 됩니다:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/sijinjeon/flipdisplay/main/install.sh)"
```

또는 저장소를 클론해서 실행할 수도 있습니다:

```bash
git clone https://github.com/sijinjeon/flipdisplay.git
cd flipdisplay
./install.sh
```

인스톨러가 **모든 것을 자동으로 처리**합니다:

1. 필수 도구 자동 설치 (Homebrew, BetterDisplay, displayplacer, SwiftBar)
2. 연결된 모니터 목록에서 전환할 서브 모니터 선택
3. 입력 소스 번호 설정 (HDMI / USB-C / DisplayPort)
4. 설정 저장 (`~/.flipdisplay.conf`)
5. 스크립트 배포 (`~/flipdisplay-plugins/`)
6. SwiftBar 플러그인 폴더 자동 지정 + 실행

설치가 끝나면 바로 메뉴바에서 🖥 아이콘을 클릭하여 전환할 수 있습니다.

### Raycast 단축키 (선택)

Raycast를 사용하면 단축키로도 전환할 수 있습니다.

1. Raycast → Settings → Extensions → Scripts → Add Directories
2. `~/flipdisplay-plugins/` 추가
3. "Display 전환" 검색 후 원하는 단축키 지정

---

## 수동 설정

인스톨러 없이 직접 설정하려면:

### 1. 모니터 정보 확인

```bash
displayplacer list
```

전환할 서브 모니터의 `Persistent screen id`(UUID)와 모니터 이름을 확인합니다.

### 2. 설정 파일 생성

`~/.flipdisplay.conf` 파일을 직접 만듭니다:

```bash
MONITOR_NAME="DELL U2720Q"
FLIPDISPLAY_UUID="서브-모니터-UUID-값"
FLIPDISPLAY_INPUT_SECONDARY="17"
FLIPDISPLAY_INPUT_PRIMARY="27"
```

- `FLIPDISPLAY_INPUT_SECONDARY` — 서브 Mac이 서브 모니터에 연결된 포트의 입력 값
- `FLIPDISPLAY_INPUT_PRIMARY` — 메인 Mac이 서브 모니터에 연결된 포트의 입력 값

### 3. DDC 입력 소스 값 참고

| 입력 | 값 |
|---|---|
| DisplayPort 1 | 15 |
| DisplayPort 2 | 16 |
| HDMI 1 | 17 |
| HDMI 2 | 18 |
| USB-C / Thunderbolt | 27 |

### 4. 스크립트 배포

```bash
mkdir -p ~/flipdisplay-plugins
cp display-switch.1s.sh toggle-display.sh detect-monitor.sh ~/flipdisplay-plugins/
chmod +x ~/flipdisplay-plugins/*.sh
```

---

## 컴퓨터 초기화 후 재설치

위의 설치 명령어를 다시 실행하면 됩니다:

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/sijinjeon/flipdisplay/main/install.sh)"
```

인스톨러가 모든 의존성을 다시 설치하고, 모니터 이름으로 UUID를 자동 감지하므로 이전과 동일하게 동작합니다.

---

## 파일 구조

```
flipdisplay/
├── README.md                ← 이 문서
├── install.sh               ← 대화형 인스톨러
├── display-switch.1s.sh     ← SwiftBar 메뉴바 플러그인
├── toggle-display.sh        ← Raycast 스크립트 커맨드
└── detect-monitor.sh        ← 모니터 UUID 자동 감지 유틸리티
```

### 설정 파일

- `~/.flipdisplay.conf` — 모니터 이름, UUID, 입력 소스 설정 (인스톨러가 생성)
- `/tmp/display_mode` — 현재 모니터 상태 (primary/secondary)

---

## 테스트 환경

- Mac Studio (M2 Ultra) + Mac mini (M4)
- DELL U2720Q × 2
- macOS Sequoia
- BetterDisplay v3.x / v4.x

---

## 라이선스

MIT
