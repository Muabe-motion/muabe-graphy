
# 오디오 재생 로직 리팩토링 문서

이 문서는 `lib/src/role/play_sound.role.dart` 파일에 존재하던 오디오 재생 관련 로직의 리팩토링 과정을 설명합니다.

## 1. 문제점

기존 코드는 하나의 `play_sound.role.dart` 파일 안에 모든 로직이 포함되어 있었습니다.

- **플랫폼 종속성**: App(모바일/데스크탑)에서 사용하는 `just_audio`와 Web(iOS)에서 사용하는 `dart:html` 기반의 코드가 한 파일에 섞여 있었습니다.
- **컴파일 오류**: `import 'dart:html' if (dart.library.io) ''` 와 같은 조건부 import를 사용했음에도, Dart 컴파일러가 앱 빌드 시 웹 전용 API(`html.window` 등)에 대한 참조를 발견하여 컴파일 오류가 발생했습니다.
- **복잡한 분기 조건**: 단순한 `App vs Web`이 아닌, `(App + non-iOS Web)` vs `iOS Web`으로 분기해야 하는 요구사항이 코드의 복잡성을 높였습니다.
    - **(핵심) iOS Web 제약사항**: iOS 웹 브라우저에서는 보안 정책상 표준 오디오 요소의 볼륨을 프로그래밍 방식으로 직접 제어할 수 없는 제약이 있습니다. 이 때문에 iOS Web 환경만 별도로 처리해야 했습니다.

## 2. 해결 목표

- **플랫폼별 코드 분리**: 각 플랫폼(App, Web)에 필요한 코드를 물리적으로 다른 파일에 격리하여 컴파일 오류를 원천적으로 해결합니다.
- **관심사의 분리 (Separation of Concerns)**:
    - 오디오 플레이어의 **공통 계약(Interface)**
    - **공통 구현체** (`JustAudioPlayerWrapper`)
    - **플랫폼별 특수 구현체** (`WebAudioPlayerWrapper`)
    - **플랫폼별 팩토리 함수** (`createPlayer`)
    - 이를 사용하는 **역할(Role)** 클래스 (`PlaySound`, `StopSound` 등)
- **유지보수성 향상**: 코드를 역할과 책임에 따라 명확하게 분리하여 이해하기 쉽고 수정하기 용이한 구조를 만듭니다.

## 3. 리팩토링 단계

리팩토링은 "조건부 Export (Conditional Export)"라는 Dart의 표준적인 기능을 활용하여 진행되었습니다.

### 3.1. 공통 인터페이스 분리

- **생성 파일**: `lib/src/role/audio_player_interface.dart`
- **목적**: 모든 오디오 플레이어 구현체가 따라야 할 단일 계약(추상 클래스)을 정의합니다. 이를 통해 `PlaySound`와 같은 역할(Role) 클래스가 구체적인 구현에 의존하지 않고, 인터페이스에만 의존하도록 만듭니다.

### 3.2. 공통 구현체 분리

- **생성 파일**: `lib/src/role/audio_player_common.dart`
- **목적**: 여러 플랫폼에서 공통으로 사용되는 기본 오디오 플레이어(`JustAudioPlayerWrapper`)를 정의합니다. `just_audio` 패키지는 App과 Web(non-iOS)을 모두 지원하므로 공통 구현체로 적합합니다.

### 3.3. 플랫폼별 팩토리(Factory) 및 특수 구현체 정의

각 플랫폼에 맞는 `createPlayer` 팩토리 함수를 정의하여, 어떤 플레이어 인스턴스를 생성할지 결정하는 책임을 분리했습니다.

#### App (모바일/데스크탑)
- **파일**: `lib/src/role/audio_player_app.dart`
- **역할**: Native App 환경을 위한 진입점입니다.
- **로직**: `createPlayer` 함수는 항상 공통 구현체인 `JustAudioPlayerWrapper`를 생성하여 반환합니다.

#### Web
- **파일**: `lib/src/role/audio_player_web.dart`
- **역할**: Web 환경을 위한 진입점입니다.
- **로직**:
    1. **iOS Web 제약사항 해결**: iOS 웹 브라우저에서 프로그래밍 방식의 볼륨 제어를 구현하기 위해, **Web Audio API**와 **`GainNode`**를 사용하는 `WebAudioPlayerWrapper`를 이 파일 내에 특별히 정의했습니다. 이를 통해 `dart:html` 및 `dart:js` 의존성을 이 파일 안으로 완벽히 격리했습니다.
    2. `createPlayer` 함수 내에서 `_isIOSWeb` 변수를 통해 **런타임(runtime)**에 브라우저 환경을 확인합니다.
    3. iOS Web이면 특수 구현체인 `WebAudioPlayerWrapper`를, 그 외의 모든 웹 환경이면 공통 구현체인 `JustAudioPlayerWrapper`를 생성하여 반환합니다.

### 3.4. 조건부 노출을 위한 Facade 생성

- **생성 파일**: `lib/src/role/audio_player.dart`
- **목적**: 오디오 모듈의 유일한 공개 진입점(Facade) 역할을 합니다. 외부에서는 이 파일만 import 합니다.
- **로직**: 조건부 `export` 구문을 사용하여 빌드 환경에 따라 `audio_player_app.dart` 또는 `audio_player_web.dart` 중 단 하나만 외부에 노출시킵니다.
  ```dart
  export 'audio_player_stub.dart' // 기본
      if (dart.library.html) 'audio_player_web.dart' // 웹 빌드 시
      if (dart.library.io) 'audio_player_app.dart'; // 앱 빌드 시
  ```

### 3.5. 기존 `play_sound.role.dart` 수정

- **목적**: 새로 구성된 오디오 모듈을 사용하도록 기존 역할을 리팩토링합니다.
- **변경 사항**:
    - 모든 플레이어 구현 클래스(`JustAudioPlayerWrapper`, `WebAudioPlayerWrapper` 등)와 팩토리 클래스를 제거했습니다.
    - `dart:html`, `just_audio` 등 플랫폼 종속적인 import 구문을 모두 제거했습니다.
    - 유일한 진입점인 `import 'audio_player.dart';`만 남겼습니다.
    - 플레이어 생성 로직을 `AudioPlayerFactory.create(id)`에서 `createPlayer(id)`로 단순화했습니다. `createPlayer`는 조건부 export 덕분에 현재 플랫폼에 맞는 함수가 자동으로 연결됩니다.

## 4. 최종 구조

```
lib/src/role/
├── play_sound.role.dart        # (수정됨) 오디오 재생/중지/볼륨 조절 역할(Role) 정의
|
├── audio_player.dart           # (신규) Facade: 플랫폼에 맞는 파일을 조건부로 외부에 노출
├── audio_player_interface.dart # (신규) 모든 플레이어가 구현해야 할 인터페이스 정의
├── audio_player_common.dart    # (신규) App과 Web(non-iOS)에서 공통으로 사용할 구현체(JustAudioPlayerWrapper)
├── audio_player_app.dart       # (신규) App용 팩토리(createPlayer)
├── audio_player_web.dart       # (신규) Web용 팩토리(createPlayer) 및 특수 구현체(WebAudioPlayerWrapper)
└── audio_player_stub.dart      # (신규) 지원되지 않는 환경을 위한 기본 파일
```

## 5. 요약

이번 리팩토링을 통해 플랫폼 종속 코드를 완전히 분리하여 컴파일 문제를 해결했으며, 역할과 책임에 따라 코드를 명확하게 나눔으로써 향후 유지보수와 확장이 훨씬 용이한 구조를 완성했습니다.
