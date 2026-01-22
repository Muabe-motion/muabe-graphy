// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use, avoid_dynamic_calls, undefined_function

import 'dart:async';
import 'dart:html' as html;
import 'dart:js' as js;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:graphy/src/role/audio/audio_player_common.dart';
import 'package:graphy/src/role/audio/audio_player_interface.dart';
import 'package:just_audio/just_audio.dart';

bool get _isIOSWeb {
  if (!kIsWeb) return false;
  try {
    final userAgent = html.window.navigator.userAgent;
    return userAgent.contains('iPad') ||
        userAgent.contains('iPhone') ||
        userAgent.contains('iPod');
  } catch (e) {
    return false;
  }
}

bool _isNetworkUrl(String path) {
  return path.startsWith('http') || path.startsWith('https');
}

AudioPlayerInterface createPlayer(String id) {
  if (_isIOSWeb) {
    return WebAudioPlayerWrapper(id);
  } else {
    return JustAudioPlayerWrapper(
      AudioPlayer(handleAudioSessionActivation: false),
    );
  }
}

/// Web Audio API 래퍼 구현체 (iOS 웹전용)
class WebAudioPlayerWrapper implements AudioPlayerInterface {
  final String id;
  static dynamic _sharedAudioContext;

  dynamic _gainNode;
  dynamic _sourceNode;
  bool _isContextInitialized = false;
  bool _isLoop = false;
  double _currentVolume = 1.0;

  // New fields for pause/resume
  double _startTime = 0;
  double _startOffset = 0;
  bool _internalIsPaused = false;
  bool _isProgrammaticStop = false;

  static final Map<String, dynamic> _audioBuffers = {};
  Timer? _fadeTimer;

  WebAudioPlayerWrapper(this.id);

  /// AudioContext 초기화 (사용자 제스처 내에서 호출)
  Future<void> _initializeContext() async {
    if (_isContextInitialized || !kIsWeb) return;

    try {
      if (_sharedAudioContext == null) {
        final audioContextConstructor =
            js.context['AudioContext'] ?? js.context['webkitAudioContext'];
        if (audioContextConstructor == null) {
          return;
        }
        _sharedAudioContext =
            js.JsObject(audioContextConstructor as js.JsFunction);
      }

      // 컨텍스트 상태 확인 및 재개
      if (_sharedAudioContext['state'] == 'suspended') {
        final completer = Completer<void>();
        final resumePromise = _sharedAudioContext.callMethod('resume');
        resumePromise
            .callMethod('then', [js.allowInterop((_) => completer.complete())]);
        await completer.future.timeout(const Duration(seconds: 2));
      }

      if (_sharedAudioContext['state'] == 'running') {
        _gainNode = _sharedAudioContext.callMethod('createGain');
        _gainNode.callMethod('connect', [_sharedAudioContext['destination']]);
        _isContextInitialized = true;
      } else {}
    } catch (e) {
      _isContextInitialized = false;
    }
  }

  @override
  Future<void> loadAsset(String assetPath) async {
    await _initializeContext();

    if (!_isContextInitialized) {
      return;
    }

    if (_audioBuffers.containsKey(assetPath)) {
      return; // 이미 로드된 경우
    }

    try {
      // URL인지 asset path인지 구분하여 적절한 URL 생성
      final String url =
          _isNetworkUrl(assetPath) ? assetPath : 'assets/$assetPath';

      // Promise Chaining with Completers
      // 1. fetch(url) -> Promise<Response>
      final responseCompleter = Completer<dynamic>();
      js.context.callMethod('fetch', [url]).callMethod('then', [
        js.allowInterop((res) => responseCompleter.complete(res)),
        js.allowInterop((err) =>
            responseCompleter.completeError(Exception('Fetch failed: $err'))),
      ]);
      final response = await responseCompleter.future;

      // 2. response.arrayBuffer() -> Promise<ArrayBuffer>
      final arrayBufferCompleter = Completer<dynamic>();
      response.callMethod('arrayBuffer').callMethod('then', [
        js.allowInterop((ab) => arrayBufferCompleter.complete(ab)),
        js.allowInterop((err) => arrayBufferCompleter
            .completeError(Exception('arrayBuffer failed: $err'))),
      ]);
      final arrayBuffer = await arrayBufferCompleter.future;

      // 3. audioContext.decodeAudioData(arrayBuffer) -> Promise<AudioBuffer>
      final decodeCompleter = Completer<dynamic>();
      _sharedAudioContext
          .callMethod('decodeAudioData', [arrayBuffer]).callMethod('then', [
        js.allowInterop((decoded) => decodeCompleter.complete(decoded)),
        js.allowInterop((err) => decodeCompleter
            .completeError(Exception('decodeAudioData failed: $err'))),
      ]);
      final audioBuffer = await decodeCompleter.future;

      _audioBuffers[assetPath] = audioBuffer;
      _currentAssetPath = assetPath; // 현재 로드된 에셋 경로 저장
    } catch (e) {
      // Ignore
    }
  }

  String? _currentAssetPath;

  @override
  Future<void> play({bool loop = false, double volume = 1.0}) async {
    if (isPlaying) {
      pause();
    }

    if (!_isContextInitialized ||
        _currentAssetPath == null ||
        !_audioBuffers.containsKey(_currentAssetPath)) {
      return;
    }

    _isLoop = loop;
    _currentVolume = volume;

    _sourceNode = _sharedAudioContext.callMethod('createBufferSource');
    _sourceNode['buffer'] = _audioBuffers[_currentAssetPath];
    _sourceNode['loop'] = _isLoop;
    _sourceNode.callMethod('connect', [_gainNode]);
    setVolume(_currentVolume);

    // Attach onended listener
    _isProgrammaticStop = false; // Reset flag before attaching listener
    _sourceNode.callMethod('addEventListener', [
      'ended',
      js.allowInterop((_) {
        if (!_isProgrammaticStop) {
          // Only reset if it was a natural end
          _startOffset = 0;
          _startTime = 0;
          _internalIsPaused = false;
        }
        _sourceNode = null; // Always clear the source node
        _isProgrammaticStop = false; // Reset the flag after handling
      })
    ]);

    final bufferDuration =
        (_sourceNode['buffer']['duration'] as num).toDouble();
    if (_isLoop && bufferDuration > 0) {
      _startOffset %= bufferDuration;
    }

    if (!_isLoop && _startOffset >= bufferDuration) {
      _startOffset = 0;
    }

    _startTime = (_sharedAudioContext['currentTime'] as num).toDouble();
    _internalIsPaused = false;
    _sourceNode.callMethod('start', [0, _startOffset]);
  }

  @override
  void stop() {
    _fadeTimer?.cancel();
    if (_sourceNode != null) {
      _isProgrammaticStop = true; // Set flag before stopping
      try {
        _sourceNode.callMethod('stop', [0]);
      } catch (e) {
        // Ignore
      }
      _sourceNode.callMethod('disconnect');
      _sourceNode = null;
    }
    _startOffset = 0;
    _startTime = 0;
    _internalIsPaused = false;
    _isProgrammaticStop = false; // Reset flag after stop is complete
  }

  @override
  void pause() {
    if (_sourceNode != null) {
      // Only proceed if there was an active source node
      _fadeTimer?.cancel();

      _isProgrammaticStop = true; // Set flag before pausing
      try {
        final currentTime =
            (_sharedAudioContext['currentTime'] as num).toDouble();
        _startOffset += currentTime - _startTime;

        _sourceNode.callMethod('stop', [0]);
        _sourceNode.callMethod('disconnect');
      } catch (e) {
        // ignore
      } finally {
        _sourceNode = null;
        _internalIsPaused = true;
        _isProgrammaticStop = false; // Reset flag after pause is complete
      }
    } else {
      _internalIsPaused = true;
    }
  }

  @override
  Future<void> resume() async {
    if (!_internalIsPaused ||
        _currentAssetPath == null ||
        !_audioBuffers.containsKey(_currentAssetPath)) {
      await play(loop: _isLoop, volume: _currentVolume);
      return;
    }

    if (!_isContextInitialized) {
      return;
    }

    _sourceNode = _sharedAudioContext.callMethod('createBufferSource');
    _sourceNode['buffer'] = _audioBuffers[_currentAssetPath];
    _sourceNode['loop'] = _isLoop;
    _sourceNode.callMethod('connect', [_gainNode]);
    setVolume(_currentVolume);

    // Attach onended listener
    _isProgrammaticStop = false; // Reset flag before attaching listener
    _sourceNode.callMethod('addEventListener', [
      'ended',
      js.allowInterop((_) {
        if (!_isProgrammaticStop) {
          // Only reset if it was a natural end
          _startOffset = 0;
          _startTime = 0;
          _internalIsPaused = false;
        }
        _sourceNode = null; // Always clear the source node
        _isProgrammaticStop = false; // Reset the flag after handling
      })
    ]);

    final bufferDuration =
        (_sourceNode['buffer']['duration'] as num).toDouble();
    if (_isLoop && bufferDuration > 0) {
      _startOffset %= bufferDuration;
    }

    if (!_isLoop && _startOffset >= bufferDuration) {
      _startOffset = 0;
    }

    _startTime = (_sharedAudioContext['currentTime'] as num).toDouble();
    _internalIsPaused = false;
    _sourceNode.callMethod('start', [0, _startOffset]);
  }

  @override
  void setVolume(double volume) {
    if (_isContextInitialized && _gainNode != null) {
      _currentVolume = volume.clamp(0.0, 1.0);
      final gainParam = _gainNode['gain'];
      final currentTime = _sharedAudioContext['currentTime'];
      gainParam
          .callMethod('setTargetAtTime', [_currentVolume, currentTime, 0.01]);
    }
  }

  @override
  void fadeIn({
    required Duration duration,
    double targetVolume = 1.0,
    VoidCallback? onComplete,
  }) {
    if (!_isContextInitialized || _gainNode == null) {
      onComplete?.call();
      return;
    }

    final gainParam = _gainNode['gain'];
    final currentTime = _sharedAudioContext['currentTime'];

    gainParam.callMethod('cancelScheduledValues', [currentTime]);
    gainParam.callMethod('setValueAtTime', [0, currentTime]);
    gainParam.callMethod('linearRampToValueAtTime',
        [targetVolume, currentTime + (duration.inMilliseconds / 1000.0)]);

    _fadeTimer?.cancel();
    _fadeTimer = Timer(duration, () {
      _currentVolume = targetVolume;
      onComplete?.call();
    });
  }

  @override
  void fadeOut({
    required Duration duration,
    bool stopAfterFade = false,
    VoidCallback? onComplete,
  }) {
    if (!_isContextInitialized || _gainNode == null) {
      if (stopAfterFade) pause();
      onComplete?.call();
      return;
    }

    final gainParam = _gainNode['gain'];
    final currentTime = _sharedAudioContext['currentTime'];
    final currentVolume = gainParam['value'];

    gainParam.callMethod('cancelScheduledValues', [currentTime]);
    gainParam.callMethod('setValueAtTime', [currentVolume, currentTime]);
    gainParam.callMethod('linearRampToValueAtTime',
        [0, currentTime + (duration.inMilliseconds / 1000.0)]);

    _fadeTimer?.cancel();
    _fadeTimer = Timer(duration, () {
      _currentVolume = 0.0;
      if (stopAfterFade) pause();
      onComplete?.call();
    });
  }

  @override
  Future<void> seek(Duration position) async {
    final positionInSeconds = position.inMicroseconds / 1000000.0;

    if (isPlaying) {
      if (_sourceNode != null) {
        _isProgrammaticStop = true; // Set flag before stopping for seek
        try {
          _sourceNode.callMethod('stop', [0]);
        } catch (e) {
          //
        }
        _sourceNode = null;
      }
      _startOffset = positionInSeconds;
      await resume();
    } else {
      _startOffset = positionInSeconds;
    }
  }

  @override
  void setLoopMode(bool loop) {
    _isLoop = loop;
    if (_sourceNode != null) {
      _sourceNode['loop'] = loop;
    }
  }

  @override
  bool get isPlaying => _sourceNode != null && !_internalIsPaused;

  @override
  bool get isPaused => _internalIsPaused;

  @override
  double get volume => _currentVolume;

  @override
  Duration? get duration {
    if (_currentAssetPath != null &&
        _audioBuffers.containsKey(_currentAssetPath)) {
      final buffer = _audioBuffers[_currentAssetPath];
      if (buffer != null) {
        try {
          final durationInSeconds = (buffer['duration'] as num).toDouble();
          if (durationInSeconds > 0) {
            return Duration(
                microseconds: (durationInSeconds * 1000000).round());
          }
        } catch (e) {
          // ignore
        }
      }
    }
    return null;
  }

  @override
  Duration get position {
    if (!_isContextInitialized) return Duration.zero;

    double currentPositionSeconds;
    if (isPlaying) {
      final currentTime =
          (_sharedAudioContext['currentTime'] as num).toDouble();
      currentPositionSeconds = _startOffset + (currentTime - _startTime);
    } else {
      currentPositionSeconds = _startOffset;
    }

    final d = duration;
    if (_isLoop && d != null && d.inMicroseconds > 0) {
      currentPositionSeconds %= d.inMicroseconds / 1000000.0;
    }

    return Duration(microseconds: (currentPositionSeconds * 1000000).round());
  }

  @override
  bool isAssetLoaded(String assetPath) {
    return _audioBuffers.containsKey(assetPath);
  }

  @override
  void dispose() {
    stop();
    try {
      _gainNode?.callMethod('disconnect');
    } catch (e) {
      // 정리 실패 시 무시
    }
    _isContextInitialized = false;
    disposeCallback?.call();
  }

  @override
  void handleAppLifecycleState(AppLifecycleState state) {
    // Web does not need to handle app lifecycle events for audio.
  }

  @override
  void fadeTo(double volume, Duration duration, {int steps = 50}) {
    if (!_isContextInitialized || _gainNode == null) {
      return;
    }

    final gainParam = _gainNode['gain'];
    final currentTime = _sharedAudioContext['currentTime'];
    final currentVolume = gainParam['value'];

    gainParam.callMethod('cancelScheduledValues', [currentTime]);
    gainParam.callMethod('setValueAtTime', [currentVolume, currentTime]);
    gainParam.callMethod('linearRampToValueAtTime',
        [volume, currentTime + (duration.inMilliseconds / 1000.0)]);

    _fadeTimer?.cancel();
    _fadeTimer = Timer(duration, () {
      _currentVolume = volume;
    });
  }

  @override
  VoidCallback? disposeCallback;
}
