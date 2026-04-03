# Changelog

이 프로젝트의 주요 변경 사항을 기록합니다.
형식은 [Keep a Changelog](https://keepachangelog.com/ko/1.0.0/)를 따릅니다.

## [Unreleased]

### Added
- 모니터 UUID 자동 감지 기능 (`detect-monitor.sh`) — 모니터 이름 기반으로 UUID를 자동 검색하여 컴퓨터 초기화 후에도 재설정 없이 동작
- 설정 파일 (`~/.flipdisplay.conf`) 기반 구조 — UUID, 모니터 이름, 입력 소스를 설정 파일에서 관리
- 원라인 원격 설치 지원 — `curl` 한 줄로 GitHub에서 직접 설치 가능
- BetterDisplay `brew install --cask` 자동 설치
- SwiftBar 플러그인 폴더 자동 지정 (`defaults write`) 및 자동 실행

### Changed
- README.md 한글로 전면 재작성 — 두 대의 Mac + 두 대의 모니터 환경에서 서브 모니터만 전환하는 사용 시나리오로 설명 변경
- `install.sh` 전면 개선 — 모니터 번호 선택 방식, 원격/로컬 겸용 스크립트 배포, 설치 후 수동 설정 단계 제거
- `display-switch.1s.sh`, `toggle-display.sh` — 하드코딩 UUID 제거, 설정 파일 로드 + UUID 자동 감지 함수 내장
- 필요 도구를 필수/선택으로 분리 (SwiftBar 필수, Raycast 선택)
