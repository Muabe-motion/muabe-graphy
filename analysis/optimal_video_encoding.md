# 최적 비디오 인코딩 가이드

Flutter `media_kit`과 `video_player` 호환성을 위한 최적의 비디오 인코딩 명령어 모음

## 기본 호환성 인코딩 (권장)

### 표준 호환성 인코딩
모든 문제를 해결하는 범용 인코딩 설정:

```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -level 4.0 \
  -pix_fmt yuv420p \
  -crf 23 \
  -preset medium \
  -bf 2 \
  -g 30 \
  -keyint_min 15 \
  -sc_threshold 40 \
  -c:a aac \
  -b:a 128k \
  -ac 2 \
  -ar 44100 \
  -movflags +faststart \
  output.mp4
```

**설정 설명:**
- `profile:v high`: B-frames 지원으로 GOP 구조 안정화
- `bf 2`: B-frames 추가로 초기 프레임 문제 해결
- `pix_fmt yuv420p`: 8-bit SDR로 색상 호환성 보장
- `g 30, keyint_min 15`: 안정적인 키프레임 간격
- `movflags +faststart`: 웹 스트리밍 최적화

## 문제별 특화 인코딩

### 1. 회전 메타데이터 제거 + HDR→SDR 변환

HDR 비디오의 회전 메타데이터 제거 및 SDR 변환:

```bash
# 90도 시계방향 회전 (원본이 -90도인 경우)
ffmpeg -i input.mp4 \
  -vf "transpose=1,zscale=t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p" \
  -c:v libx264 \
  -profile:v high \
  -crf 23 \
  -bf 2 \
  -c:a copy \
  -movflags +faststart \
  output.mp4

# 180도 회전
ffmpeg -i input.mp4 -vf "transpose=2,transpose=2" [other_options] output.mp4

# 270도 회전 (90도 반시계방향)
ffmpeg -i input.mp4 -vf "transpose=2" [other_options] output.mp4
```

### 2. B-frame 문제 해결

Constrained Baseline → High Profile 변환:

```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -bf 2 \
  -g 60 \
  -force_key_frames "expr:gte(t,n_forced*2)" \
  -crf 23 \
  -c:a copy \
  output.mp4
```

### 3. PTS (Presentation Time Stamp) 음수 문제 해결

media_kit에서 seek 시 영상 끝으로 튀는 문제 해결:

```bash
# 방법 1: 타임스탬프만 수정 (재인코딩 없음, 빠름)
ffmpeg -i input.mp4 -c copy -avoid_negative_ts make_zero output.mp4

# 방법 2: 더 정확한 타임스탬프 수정
ffmpeg -i input.mp4 -c copy -muxdelay 0 -muxpreload 0 output.mp4
```

**문제 진단 방법:**
```bash
# 음수 PTS 확인
ffprobe -v quiet -show_entries packet=pts_time -select_streams v:0 input.mp4 | head -5
```

**결과 예시:**
- **문제있는 비디오**: `pts_time=-0.041667` (음수로 시작)
- **정상 비디오**: `pts_time=0.000000` (0부터 시작)

### 4. HDR → SDR 톤매핑

HDR 비디오의 SDR 변환 (고품질):

```bash
ffmpeg -i input.mp4 \
  -vf "zscale=t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p" \
  -c:v libx264 \
  -preset medium \
  -crf 23 \
  -c:a copy \
  output.mp4
```

## 품질별 인코딩 옵션

### 고품질 (큰 파일 크기)
```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -crf 18 \
  -preset slower \
  -bf 3 \
  -pix_fmt yuv420p \
  -c:a aac -b:a 192k \
  -movflags +faststart \
  output_hq.mp4
```

### 중간 품질 (권장)
```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -crf 23 \
  -preset medium \
  -bf 2 \
  -pix_fmt yuv420p \
  -c:a aac -b:a 128k \
  -movflags +faststart \
  output_mq.mp4
```

### 압축 우선 (작은 파일 크기)
```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -crf 28 \
  -preset fast \
  -bf 1 \
  -pix_fmt yuv420p \
  -c:a aac -b:a 96k \
  -movflags +faststart \
  output_lq.mp4
```

## 특수 상황별 명령어

### 세로 비디오 (Portrait) 최적화
```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -crf 23 \
  -bf 2 \
  -vf "scale=-2:1280" \
  -pix_fmt yuv420p \
  -c:a aac -b:a 128k \
  -movflags +faststart \
  output_portrait.mp4
```

### 짧은 비디오 (3초 이하) 최적화
```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -crf 20 \
  -bf 1 \
  -g 15 \
  -keyint_min 5 \
  -pix_fmt yuv420p \
  -c:a copy \
  -movflags +faststart \
  output_short.mp4
```

### iOS 최적화
```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -level 4.1 \
  -crf 23 \
  -bf 2 \
  -pix_fmt yuv420p \
  -c:a aac -profile:a aac_low -b:a 128k \
  -movflags +faststart \
  output_ios.mp4
```

### Android 최적화
```bash
ffmpeg -i input.mp4 \
  -c:v libx264 \
  -profile:v high \
  -level 4.0 \
  -crf 23 \
  -bf 2 \
  -pix_fmt yuv420p \
  -c:a aac -b:a 128k \
  -movflags +faststart \
  output_android.mp4
```

## 빠른 진단 및 수정

### 비디오 정보 확인
```bash
ffprobe -v quiet -print_format json -show_format -show_streams input.mp4
```

### 주요 확인 항목
```bash
# 회전 메타데이터 확인
ffprobe -v quiet -select_streams v:0 -show_entries stream_side_data input.mp4

# B-frame 확인
ffprobe -v quiet -select_streams v:0 -show_entries stream=has_b_frames input.mp4

# 음수 PTS 확인 (media_kit 호환성)
ffprobe -v quiet -show_entries packet=pts_time -select_streams v:0 input.mp4 | head -5

# 색상 공간 확인
ffprobe -v quiet -select_streams v:0 -show_entries stream=color_space,color_transfer,color_primaries,pix_fmt input.mp4
```

### 원클릭 자동 수정
모든 호환성 문제를 한 번에 해결:

```bash
#!/bin/bash
# auto_fix_video.sh

INPUT="$1"
OUTPUT="${INPUT%.*}_fixed.${INPUT##*.}"

ffmpeg -i "$INPUT" \
  -c:v libx264 \
  -profile:v high \
  -level 4.0 \
  -pix_fmt yuv420p \
  -crf 23 \
  -preset medium \
  -bf 2 \
  -g 30 \
  -keyint_min 15 \
  -vf "scale=trunc(iw/2)*2:trunc(ih/2)*2" \
  -c:a aac \
  -b:a 128k \
  -ac 2 \
  -ar 44100 \
  -movflags +faststart \
  -y "$OUTPUT"

echo "Fixed video saved as: $OUTPUT"
```

사용법:
```bash
chmod +x auto_fix_video.sh
./auto_fix_video.sh problematic_video.mp4
```

## 성능 최적화 팁

### 병렬 처리 (멀티코어 활용)
```bash
ffmpeg -i input.mp4 -threads 0 [other_options] output.mp4
```

### 하드웨어 가속 (Mac)
```bash
ffmpeg -i input.mp4 -c:v h264_videotoolbox -b:v 5M [other_options] output.mp4
```

### 배치 처리
```bash
#!/bin/bash
for file in *.mp4; do
    ffmpeg -i "$file" [standard_options] "fixed_${file}"
done
```

## 추천 워크플로우

1. **비디오 분석:**
   ```bash
   ffprobe -v quiet -print_format json -show_format -show_streams input.mp4 > analysis.json
   ```

2. **호환성 인코딩:**
   ```bash
   ffmpeg -i input.mp4 [standard_compatibility_options] output.mp4
   ```

3. **테스트:**
   - 두 플레이어에서 재생 테스트
   - 밝기/색상 일치 확인
   - 첫 프레임 표시 확인

4. **최적화:**
   - 필요시 CRF 조정 (품질 vs 크기)
   - 특수 요구사항에 맞는 추가 옵션 적용