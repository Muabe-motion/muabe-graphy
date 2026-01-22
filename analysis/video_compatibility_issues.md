# Video Player 호환성 문제 분석 및 해결 방안

## 개요

Flutter 앱에서 `media_kit`과 `video_player` 패키지를 혼합 사용할 때 발생하는 주요 호환성 문제들과 해결 방안을 정리한다.

## 주요 문제점

### 1. 회전 메타데이터 크래시 문제

#### 현상
- 회전 메타데이터(`-90도` 등)가 포함된 HEVC 10-bit 비디오에서 `media_kit` 크래시 발생
- "Creating Video widget" 까지 성공 후 실제 렌더링 중 크래시
- "Lost connection to device" 네이티브 레벨 하드웨어 디코더 크래시

#### 원인
- **로그에서 발견된 문제점:**
  - `width: 720.0, height: 1280.0`으로 표시됨
  - 실제 비디오는 `1280x720 (가로형)`에 `-90도` 회전 메타데이터
- **크래시 원인:**
  1. Video 위젯이 실제 렌더링할 때 회전된 HEVC 10-bit 비디오 처리 중 크래시
  2. `media_kit`의 하드웨어 디코더가 회전 메타데이터 처리 실패
  3. "Lost connection to device" = 네이티브 레벨에서 하드웨어 디코더 크래시

#### 해결 방안
1. **비디오 회전 제거 및 포맷 변환:**
   ```bash
   ffmpeg -i assets/videos/body.mp4 -c:v libx264 -pix_fmt yuv420p -crf 23 -vf "transpose=1" assets/videos/body_fixed.mp4
   ```

2. **임시 테스트용 간단한 비디오로 교체:**
   - 다른 H.264 8-bit 비디오로 먼저 테스트해보세요

3. **media_kit에서 회전 메타데이터 무시:**
   ```dart
   _videoController = VideoController(
     _player!,
     configuration: const VideoControllerConfiguration(
       // 회전 메타데이터 무시할 수 있는 옵션이 있는지 확인 필요
     ),
   );
   ```

### 2. B-frame 부재로 인한 첫 프레임 문제

#### 현상
- `ive.mp4`에서 비디오 로드 시 첫 번째 프레임 이외의 다른 프레임이 먼저 화면에 표시됨
- 마지막 프레임으로 시작하는 현상

#### 원인
- **비디오 특성 분석:**
  1. **B-frames 부재:** `"has_b_frames": 0`
  2. **Constrained Baseline 프로필:** 단순한 인코딩 프로필
  3. **낮은 프레임률:** 20fps (다른 비디오들은 대부분 30fps)
  4. **짧은 길이:** 3.245초, 75프레임만 존재

- **B-frames 부재로 인한 키프레임 구조 차이:**
  - **B-frames가 있는 비디오:** 복잡한 프레임 구조로 `media_kit`이 첫 번째 키프레임을 정확히 찾음
  - **B-frames가 없는 비디오:** 모든 프레임이 독립적이어서 `media_kit`의 초기 위치 설정이 혼란됨

- **Constrained Baseline 프로필의 특성:**
  - 모바일 최적화된 단순 프로필
  - 프레임 간 참조 구조가 단순함
  - `media_kit`의 libmpv가 이런 단순한 구조에서 초기 위치를 잘못 설정할 가능성

#### 해결 방안
1. **명시적 seek 추가 (이미 적용됨):**
   ```dart
   await _player!.seek(Duration.zero);
   ```

2. **비디오 재인코딩 (근본 해결):**
   ```bash
   ffmpeg -i ive.mp4 -c:v libx264 -profile:v high -bf 2 ive_fixed.mp4
   ```

### 3. HDR/색상 공간 호환성 문제

#### 현상
- `body.mp4`에서 `media_kit`과 `video_player` 간 밝기 차이 발생
- `media_kit`: 밝은 표시
- `video_player`: 어두운 표시

#### 원인
- **비디오가 HDR/Dolby Vision 포맷:**
  - **픽셀 포맷:** `yuv420p10le` (10비트 HDR)
  - **색상 공간:** `bt2020nc` (Wide Color Gamut)
  - **전송 특성:** `arib-std-b67` (HLG - Hybrid Log Gamma)
  - **Dolby Vision:** Profile 8 지원

- **플레이어별 HDR 지원 차이:**
  - **media_kit:** HDR 메타데이터를 제대로 인식하고 HDR 렌더링
  - **video_player:** HDR 지원 부족으로 SDR로 톤매핑하여 어둡게 표시

#### 해결 방안
1. **SDR 변환 (권장):**
   ```bash
   ffmpeg -i body.mp4 -vf "zscale=t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p" -c:v libx264 -preset medium -crf 23 -c:a copy body_sdr.mp4
   ```

2. **media_kit 사용 권장** (HDR 지원 우수)

3. **video_player HDR 옵션 활성화** (가능한 경우)

## iOS 시뮬레이터 특이사항

### 특성
- **하드웨어 가속 차이:**
  - 시뮬레이터: x86/ARM Mac CPU로 에뮬레이션
  - 실제 디바이스: 전용 비디오 하드웨어 디코더

- **HEVC 10-bit 지원:**
  - 시뮬레이터: 소프트웨어 디코더만 가능
  - 실제 디바이스: 하드웨어 HEVC 디코더 내장

- **회전 메타데이터 처리:**
  - 시뮬레이터: libmpv가 직접 처리 (불안정)
  - 실제 디바이스: iOS VideoToolbox가 처리 (안정적)

### 권장 사항
실제 디바이스에서 정상 작동한다면 이는 시뮬레이터의 제한사항이므로 크게 걱정하지 않아도 됩니다.

## 플랫폼별 차이점 요약

| 구분 | iOS 시뮬레이터 | 실제 디바이스 차이점 |
|------|---------------|---------------------|
| 하드웨어 가속 처리 | x86/ARM Mac CPU로 에뮬레이션 | 전용 비디오 하드웨어 디코더 |
| HEVC 10-bit 지원 | 소프트웨어 디코더만 가능 | 하드웨어 HEVC 디코더 내장 |
| 회전 메타데이터 처리 | libmpv가 직접 처리 (불안정) | iOS VideoToolbox가 처리 (안정적) |

## 결론

원본 `ive.mp4`의 GOP 구조 오류(I-frame 부재)가 `media_kit`의 초기 프레임 선택 알고리즘을 혼란시켰습니다. 재인코딩 후:
- 첫 번째 프레임이 I-frame으로 생성
- B-frames 추가로 정상적인 GOP 구조 구성
- `media_kit`이 정상적으로 첫 번째 프레임부터 시작

모든 문제는 비디오의 인코딩 방식과 메타데이터 구조에서 비롯되며, 적절한 재인코딩으로 해결 가능합니다.