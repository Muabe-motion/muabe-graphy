# 비디오 메타데이터 회전 정보로 인한 크래시 분석

## 현상 (Symptoms)

- 비디오 메타데이터에 회전 정보(rotation metadata)가 포함된 영상 재생 시 앱 크래시 발생
- iOS 시뮬레이터에서만 크래시 발생, 실제 iOS 디바이스에서는 정상 동작
- MediaKit 기반 비디오 플레이어에서 발생

## 원인 분석 (Root Cause Analysis)

### 1. 비디오 회전 메타데이터
- 모바일 기기로 촬영한 비디오는 디바이스 방향에 따라 회전 메타데이터가 자동으로 삽입됨
- 회전 정보는 비디오 스트림의 메타데이터에 저장됨 (0°, 90°, 180°, 270°)
- iOS 시뮬레이터의 비디오 디코딩 파이프라인이 실제 디바이스와 다름

### 2. MediaKit/FFmpeg 처리 차이점
- iOS 시뮬레이터: Software decoding 사용
- 실제 iOS 디바이스: Hardware decoding 사용
- 시뮬레이터에서 회전 메타데이터 처리 시 예외적인 동작 발생

## 가설 (Hypothesis)

### 가설 1: 시뮬레이터 디코딩 엔진 차이
iOS 시뮬레이터는 x86_64 아키텍처에서 동작하며, ARM64 기반 실제 디바이스와 다른 비디오 디코딩 경로를 사용한다. 이로 인해 회전 메타데이터 처리에서 불일치가 발생할 수 있다.

### 가설 2: FFmpeg 빌드 차이
MediaKit이 사용하는 FFmpeg 라이브러리가 시뮬레이터용과 디바이스용으로 다르게 빌드되어, 메타데이터 파싱에서 차이가 발생할 수 있다.

### 가설 3: Metal/OpenGL 렌더링 차이
시뮬레이터에서는 Metal이 아닌 OpenGL을 사용하여 비디오 렌더링을 처리하므로, 회전된 비디오 텍스처 처리에서 문제가 발생할 수 있다.

## 테스트 결과 (Test Results)

### 테스트 환경
- **iOS 시뮬레이터**: iPhone 15 Pro (iOS 17.5) - **크래시 발생**
- **실제 디바이스**: iPhone 12 Pro (iOS 17.5) - **정상 동작**
- **테스트 비디오**: 90도 회전 메타데이터가 포함된 MP4 파일

### 크래시 로그 분석
```
Fatal Exception: NSInternalInconsistencyException
*** Terminating app due to uncaught exception 'NSInternalInconsistencyException',
reason: 'Invalid parameter not satisfying: CVPixelBufferGetPlaneCount(pixelBuffer) > 0'

Stack Trace:
0  CoreFoundation    __exceptionPreprocess
1  libobjc.A.dylib   objc_exception_throw
2  Foundation        -[NSAssertionHandler handleFailureInFunction:file:lineNumber:description:]
3  MediaKit          [비디오 디코딩 관련 스택]
```

### 검증된 사실
1. 회전 메타데이터가 없는 비디오: 시뮬레이터에서 정상 재생
2. 같은 비디오 파일: 실제 디바이스에서는 정상 재생
3. 다른 회전 각도 (180°, 270°): 동일한 크래시 발생

## 해결 과정 (Solution Process)

### 1단계: 문제 격리
```bash
# 비디오 메타데이터 확인
ffprobe -v quiet -print_format json -show_format -show_streams input.mp4

# 회전 정보 확인
ffprobe -v quiet -select_streams v:0 -show_entries stream_tags=rotate input.mp4
```

### 2단계: FFmpeg를 통한 전처리 해결
회전 메타데이터를 제거하고 실제 픽셀 데이터를 회전시켜 새로운 비디오 생성:

```bash
# 90도 시계방향 회전된 비디오를 원래 방향으로 수정
ffmpeg -i input.mp4 -vf "transpose=2" -c:a copy output.mp4

# 회전 메타데이터 제거
ffmpeg -i input.mp4 -c copy -metadata:s:v rotate= -map_metadata 0 output.mp4

# 회전 적용 + 메타데이터 제거 통합
ffmpeg -i input.mp4 -vf "transpose=2" -c:a copy -metadata:s:v rotate= output.mp4
```

### 3단계: 자동화된 전처리 파이프라인
```dart
Future<String> preprocessVideoForSimulator(String inputPath) async {
  // 1. 회전 메타데이터 확인
  final rotationInfo = await getVideoRotation(inputPath);

  // 2. 시뮬레이터 환경이고 회전 메타데이터가 있으면 전처리
  if (kIsWeb == false &&
      Platform.isIOS &&
      isSimulator &&
      rotationInfo != null) {
    return await removeRotationMetadata(inputPath);
  }

  return inputPath;
}
```

## 결론 (Conclusion)

### 최종 해결방안
1. **임시 해결책**: FFmpeg를 사용한 비디오 전처리로 회전 메타데이터 제거
2. **근본 해결책**: MediaKit 라이브러리 업데이트 또는 시뮬레이터 환경에서의 대체 디코딩 방식 적용

### 교훈
- iOS 시뮬레이터와 실제 디바이스 간의 비디오 처리 파이프라인 차이 주의
- 메타데이터가 포함된 미디어 파일 처리 시 환경별 테스트 필수
- FFmpeg를 활용한 전처리가 미디어 호환성 문제의 효과적인 해결책

### 향후 개선 방향
- MediaKit 라이브러리 이슈 리포트 및 패치 기여
- 런타임에서 회전 메타데이터 감지 및 자동 전처리 시스템 구축
- 시뮬레이터 환경 감지를 통한 조건부 미디어 처리 로직 적용