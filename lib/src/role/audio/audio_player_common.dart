import 'dart:async';

import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:graphy/src/role/audio/audio_player_interface.dart';
import 'package:just_audio/just_audio.dart';

bool _isNetworkUrl(String path) {
  return path.startsWith('http') || path.startsWith('https');
}

/// just_audio 래퍼 구현체
class JustAudioPlayerWrapper implements AudioPlayerInterface {
  final AudioPlayer _player;
  final _FadeController _fadeController = _FadeController();
  String? _loadedAssetPath; // 현재 로드된 에셋 경로 추적
  bool _wasPlayingBeforeBackground = false;

  JustAudioPlayerWrapper(this._player);

  /// 내부 AudioPlayer 접근용 (SceneModel 등록용)
  AudioPlayer get internalPlayer => _player;

  @override
  Future<void> loadAsset(String assetPath) async {
    /// 웹에서는 AudioSession을 설정하지 않음
    /// 안드로이드에서는 비디오 플레이 중 오디오가 재생되면 세션 주도권을 오디오가 가져가버려서
    /// 비디오 재생이 중지된.
    /// 해당 이슈 처리하기 위한 오디오 세션 처리.
    /// => media_kit 사용이후 세션 처리 필요 없어짐.
    if (!kIsWeb) {
      final session = await AudioSession.instance;
      await session.configure(const AudioSessionConfiguration.music());
    }

    // URL인지 asset path인지 구분하여 AudioSource 생성
    if (_isNetworkUrl(assetPath)) {
      await _player.setAudioSource(AudioSource.uri(Uri.parse(assetPath)));
    } else {
      await _player.setAudioSource(AudioSource.asset(assetPath));
    }
    _loadedAssetPath = assetPath; // 로드된 에셋 경로 저장
  }

  @override
  Future<void> play({bool loop = false, double volume = 1.0}) async {
    setLoopMode(loop);
    setVolume(volume);
    await _player.play();
  }

  @override
  void stop() {
    _fadeController.cancel();
    _player.stop();
  }

  @override
  void pause() {
    _fadeController.cancel();
    _player.pause();
  }

  @override
  Future<void> resume() async {
    await _player.play();
  }

  @override
  void setVolume(double volume) {
    _player.setVolume(volume.clamp(0.0, 1.0));
  }

  @override
  void fadeIn({
    required Duration duration,
    double targetVolume = 1.0,
    VoidCallback? onComplete,
  }) {
    _fadeController.fadeIn(
      player: _player,
      duration: duration,
      targetVolume: targetVolume,
      onComplete: onComplete,
    );
  }

  @override
  void fadeOut({
    required Duration duration,
    bool stopAfterFade = false,
    VoidCallback? onComplete,
  }) {
    _fadeController.fadeOut(
      player: _player,
      duration: duration,
      stopAfterFade: stopAfterFade,
      onComplete: onComplete,
    );
  }

  @override
  void setLoopMode(bool loop) {
    _player.setLoopMode(loop ? LoopMode.one : LoopMode.off);
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  @override
  bool get isPlaying => _player.playing;

  @override
  bool get isPaused => !_player.playing && _player.position > Duration.zero;

  @override
  double get volume => _player.volume;

  @override
  Duration? get duration => _player.duration;

  @override
  Duration get position => _player.position;

  @override
  bool isAssetLoaded(String assetPath) {
    return _loadedAssetPath == assetPath;
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _player.dispose();
    disposeCallback?.call();
  }

  @override
  void handleAppLifecycleState(AppLifecycleState state) {
    if (kIsWeb) return; // 웹에서는 라이프사이클 처리 안함

    if (state == AppLifecycleState.paused) {
      if (isPlaying) {
        _wasPlayingBeforeBackground = true;
        pause();
      }
    } else if (state == AppLifecycleState.resumed &&
        _wasPlayingBeforeBackground) {
      _wasPlayingBeforeBackground = false;
      play();
    } else if (state == AppLifecycleState.detached) {
      _player.dispose();
    }
  }

  @override
  void fadeTo(double volume, Duration duration, {int steps = 50}) {
    if (duration <= Duration.zero) {
      setVolume(volume);
      return;
    }

    final currentVolume = _player.volume;
    final volumeDifference = volume - currentVolume;

    if (volumeDifference == 0) return;

    final stepDuration =
        Duration(microseconds: duration.inMicroseconds ~/ steps);
    var currentStep = 0;

    Timer.periodic(stepDuration, (timer) {
      currentStep++;
      final progress = currentStep / steps;
      final newVolume = currentVolume + (volumeDifference * progress);

      setVolume(newVolume.clamp(0.0, 1.0));

      if (currentStep >= steps) {
        timer.cancel();
        setVolume(volume);
      }
    });
  }

  @override
  VoidCallback? disposeCallback;
}

class _FadeController {
  static const int defaultSteps = 50;

  Timer? _fadeTimer;
  FadeState _currentState = FadeState.none;

  FadeState get currentState => _currentState;
  bool get isActive => _currentState != FadeState.none;

  void fadeIn({
    required AudioPlayer player,
    required Duration duration,
    int steps = defaultSteps,
    double targetVolume = 1.0,
    VoidCallback? onComplete,
  }) {
    if (duration <= Duration.zero) {
      player.setVolume(targetVolume);
      onComplete?.call();
      return;
    }

    cancel();
    _currentState = FadeState.fadeIn;

    final stepDuration =
        Duration(microseconds: duration.inMicroseconds ~/ steps);
    var currentStep = 0;

    player.setVolume(0.0);

    _fadeTimer = Timer.periodic(stepDuration, (timer) {
      if (_currentState != FadeState.fadeIn) {
        timer.cancel();
        return;
      }

      currentStep++;
      final volume = (currentStep / steps) * targetVolume;
      player.setVolume(volume);

      if (currentStep >= steps) {
        timer.cancel();
        _currentState = FadeState.none;
        _fadeTimer = null;
        onComplete?.call();
      }
    });
  }

  void fadeOut({
    required AudioPlayer player,
    required Duration duration,
    int steps = defaultSteps,
    bool stopAfterFade = false,
    VoidCallback? onComplete,
  }) {
    if (duration <= Duration.zero) {
      if (stopAfterFade) player.pause();
      onComplete?.call();
      return;
    }

    cancel();
    _currentState = FadeState.fadeOut;

    final stepDuration =
        Duration(microseconds: duration.inMicroseconds ~/ steps);
    var currentStep = 0;
    final startVolume = player.volume;

    _fadeTimer = Timer.periodic(stepDuration, (timer) {
      if (_currentState != FadeState.fadeOut) {
        timer.cancel();
        return;
      }

      currentStep++;
      final volume = startVolume * (1 - currentStep / steps);
      player.setVolume(volume);

      if (currentStep >= steps) {
        timer.cancel();
        _currentState = FadeState.none;
        _fadeTimer = null;
        if (stopAfterFade) {
          player.pause();
        }
        onComplete?.call();
      }
    });
  }

  void cancel() {
    _fadeTimer?.cancel();
    _fadeTimer = null;
    _currentState = FadeState.none;
  }

  void dispose() {
    cancel();
  }
}
