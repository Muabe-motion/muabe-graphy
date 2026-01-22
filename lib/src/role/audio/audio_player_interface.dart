import 'dart:async';

import 'package:flutter/material.dart';

enum FadeState { none, fadeIn, fadeOut }

/// 통합 오디오 플레이어 인터페이스
abstract class AudioPlayerInterface {
  /// 오디오 에셋 로드
  Future<void> loadAsset(String assetPath);

  /// 사운드 재생
  Future<void> play({bool loop = false, double volume = 1.0});

  /// 사운드 중지
  void stop();

  /// 일시정지
  void pause();

  /// 재개 (일시정지된 상태에서 현재 위치부터 계속 재생)
  Future<void> resume();

  /// 볼륨 조절
  void setVolume(double volume);

  /// 페이드 인
  void fadeIn({
    required Duration duration,
    double targetVolume = 1.0,
    VoidCallback? onComplete,
  });

  /// 페이드 아웃
  void fadeOut({
    required Duration duration,
    bool stopAfterFade = false,
    VoidCallback? onComplete,
  });

  /// 루프 모드 설정
  void setLoopMode(bool loop);

  /// 시작 위치 설정
  Future<void> seek(Duration position);

  /// 앱 라이프사이클 상태 변경 처리
  void handleAppLifecycleState(AppLifecycleState state);

  /// 특정 볼륨으로 페이드
  void fadeTo(double volume, Duration duration, {int steps = 50});

  /// 현재 재생 상태
  bool get isPlaying;

  /// 일시정지 상태인지 확인
  bool get isPaused;

  /// 현재 볼륨
  double get volume;

  /// 재생 시간 (지원되지 않는 플랫폼에서는 null)
  Duration? get duration;

  /// 현재 위치 (지원되지 않는 플랫폼에서는 Duration.zero)
  Duration get position;

  /// 특정 에셋이 로드되어 있는지 확인
  bool isAssetLoaded(String assetPath);

  /// 리소스 정리
  void dispose();

  VoidCallback? disposeCallback;
}
