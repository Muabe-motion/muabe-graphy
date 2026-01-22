# 무깜빡임 비디오 전환 구현 분석

## 📋 개요

Graphy 패키지의 VideoPlayerApp에서 비디오 간 전환 시 발생하는 깜빡임 문제를 해결하고 완전 무깜빡임 전환을 구현한 과정과 결과를 분석합니다.

## 🚨 기존 문제점

### 1. 단일 Player 재사용 방식의 한계
```dart
// 문제가 있던 기존 방식
await _currentPlayer!.open(Media(newVideo), play: false);
_controllerNotifier.value = _videoController;
```

**문제점:**
- 새 비디오 로딩 시 기존 스트림 중단
- `open()` 호출 → 비디오 멈춤 → 로딩 → 재생 (깜빡임 발생)
- 사용자 경험 저하

### 2. 두 Player 동시 실행 시 Deadlock
```dart
// 시도했지만 실패했던 방식
_currentPlayer = Player();  // 기존 Player
_nextPlayer = Player();     // 새 Player → Deadlock 발생!
```

**문제점:**
- Dart SDK 버그 #51254, #51261로 인한 deadlock
- 3333 로그에서 무한 대기 상태
- 불안정한 동작과 펜딩 현상

## 🔧 해결 방안: media_kit_native_event_loop

### 1. 패키지 추가
```yaml
dependencies:
  media_kit_native_event_loop: ^1.0.4
```

### 2. 핵심 기능
- **플랫폼별 스레드 기반 이벤트 루프** 제공
- **여러 media_kit 인스턴스 동시 실행** 지원
- **Dart SDK 버그에 대한 워크어라운드** 역할

## 🏗️ 최종 구현 아키텍처

### 1. 두 Player 구조
```dart
Player? _primaryPlayer;      // 메인 Player
VideoController? _primaryController;
Player? _secondaryPlayer;    // 백그라운드 Player
VideoController? _secondaryController;
bool _usingPrimary = true;   // 현재 사용 중인 Player 추적
```

### 2. 백그라운드 로딩 프로세스
```dart
Future<void> _prepareNextVideo(String assetPath, VideoSourceType type) async {
  // 1. 비활성 Player에서 백그라운드 로딩
  final nextPlayer = _inactivePlayer!;
  await nextPlayer.open(Media(assetPath), play: false);  // 기존 재생 중단 없음!

  // 2. 메타데이터 로딩 대기
  await _waitForBackgroundVideoDimensions(nextPlayer);

  // 3. 즉시 Player 전환
  _usingPrimary = !_usingPrimary;
  _controllerNotifier.value = _activeController;  // 무깜빡임!
}
```

### 3. Helper 메서드들
```dart
// 현재 활성 Player 반환
Player? get _activePlayer => _usingPrimary ? _primaryPlayer : _secondaryPlayer;

// 현재 활성 Controller 반환
VideoController? get _activeController => _usingPrimary ? _primaryController : _secondaryController;

// 비활성 Player 반환 (미리 로딩용)
Player? get _inactivePlayer => _usingPrimary ? _secondaryPlayer : _primaryPlayer;
```

## 🎯 동작 원리

### 1. 초기화
```
Primary Player ✅ (첫 번째 비디오 로드)
Secondary Player ⏳ (대기 상태)
_usingPrimary = true
```

### 2. 전환 요청 시
```
Primary Player 🎬 (현재 재생 중)
Secondary Player ⏳ (백그라운드에서 다음 비디오 로딩)
```

### 3. 로딩 완료 후
```
Primary Player 🎬 (이전 비디오)
Secondary Player ✅ (새 비디오 준비 완료)
```

### 4. 즉시 전환
```
_usingPrimary = false  // 플래그 변경
UI → Secondary Player로 즉시 전환 (무깜빡임!)
```

### 5. 다음 전환 준비
```
Primary Player ⏳ (다음 비디오 로딩 대기)
Secondary Player 🎬 (현재 재생 중)
```

## 📊 성능 비교

| 구분 | 이전 방식 | 현재 방식 |
|------|----------|----------|
| 전환 속도 | 0.5~1초 지연 | 즉시 전환 |
| 깜빡임 | 발생 | 완전 제거 |
| 안정성 | 불안정 (deadlock) | 안정적 |
| 리소스 사용 | Player 1개 | Player 2개 |
| 사용자 경험 | 나쁨 | 우수 |

## 🔍 로그 패턴 분석

### 성공적인 전환 로그
```
[Bobby] 1111 - Starting background video preparation
[Bobby] 2222 - Loading on inactive player (background)
[Bobby] 3333 - Background video loaded, waiting for metadata
[Bobby] 4444 - Background metadata ready, switching players
[Bobby] 5555 - Player switched successfully - seamless transition!
```

### 핵심 포인트
- **1111~2222**: 백그라운드 Player 준비
- **3333**: 이전에 여기서 멈췄었음 (deadlock)
- **4444~5555**: native_event_loop 덕분에 정상 완료

## 🚀 결과 및 효과

### 1. 완전 무깜빡임 전환 달성
- 사용자가 전환을 눈치채지 못할 정도의 매끄러운 경험
- 기존 비디오 중단 없이 백그라운드 준비

### 2. 성능 향상
- 전환 지연 시간 제거
- 안정적인 멀티 Player 운영

### 3. 확장성
- 향후 더 복잡한 비디오 전환 효과 적용 가능
- 플레이리스트 기능과의 연동 용이

## 🔮 향후 개선 방향

### 1. 메모리 최적화
- 사용하지 않는 Player의 리소스 관리
- 메모리 사용량 모니터링

### 2. 추가 전환 효과
- Fade, Slide 등 다양한 전환 애니메이션
- 사용자 정의 전환 효과

### 3. 에러 핸들링 강화
- 백그라운드 로딩 실패 시 fallback
- 네트워크 문제 대응

## 📝 결론

`media_kit_native_event_loop` 패키지를 활용한 두 Player 구조는 비디오 전환 시 발생하는 깜빡임 문제를 완전히 해결했습니다.

핵심은 **기존 재생을 중단하지 않고 백그라운드에서 다음 비디오를 미리 준비**하는 것이며, 이를 통해 사용자에게 끊김 없는 매끄러운 비디오 재생 경험을 제공할 수 있게 되었습니다.

---

**작성일**: 2025-09-24
**관련 파일**: `lib/src/role/video/video_player_app.dart`
**주요 의존성**: `media_kit_native_event_loop: ^1.0.4`