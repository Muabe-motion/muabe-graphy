// ignore_for_file: avoid_classes_with_only_static_members

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/event_state.behavior.dart';
import 'package:graphy/src/role/audio/audio_player.dart';

/// 사운드 재생 클래스
///
/// EventState에 따라 오디오를 재생하는 Role
/// - ID 기반 플레이어 관리로 중복 생성 방지
/// - fade in/out 지원
/// - 자동 fade out (곡 끝나기 전)
/// - 루프 재생 지원
/// - 시작 위치 설정 가능
///
/// 파라미터:
/// - id: 오디오 플레이어 식별자 (같은 ID는 하나의 플레이어 공유)
/// - asset: 오디오 파일 경로
/// - state: 재생을 트리거할 EventState
/// - fadeInDuration: fade in 시간 (기본값: Duration.zero)
/// - fadeOutDuration: 자동 fade out 시간 (기본값: Duration.zero)
/// - loop: 반복 재생 여부 (기본값: false)
/// - fadeSteps: fade 단계 수 (기본값: 50)
/// - initialVolume: 초기 볼륨 0.0~1.0 (기본값: 1.0)
/// - startPosition: 시작 위치 (null=이전 위치에서 계속, Duration.zero=처음부터)

@RoleReflectable()
class PlaySound extends Role<EventStateBehavior, EventStateInfo>
    with WidgetsBindingObserver {
  final String id;
  final String asset;
  final EventState state;
  final Duration fadeInDuration;
  final Duration fadeOutDuration;
  final bool loop;
  final int fadeSteps;
  final double initialVolume;
  final Duration? startPosition;

  late AudioPlayerInterface _player;
  Timer? _positionCheckTimer;
  bool _hasStartedAutoFadeOut = false;
  bool _hasPlayedBefore = false; // 이전에 재생한 적이 있는지 추적

  PlaySound({
    required this.id,
    required this.asset,
    required this.state,
    this.fadeInDuration = Duration.zero,
    this.fadeOutDuration = Duration.zero,
    this.loop = false,
    this.fadeSteps = 50,
    this.initialVolume = 1.0,
    this.startPosition,
  }) : assert(initialVolume >= 0.0 && initialVolume <= 1.0,
            'Initial volume must be between 0.0 and 1.0') {
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final sceneModel = actor.controller.sceneModel;
      final existingPlayer = sceneModel.audioPlayer(id);

      if (existingPlayer != null) {
        _player = existingPlayer;
      } else {
        _player = createPlayer(id);
        _player.disposeCallback = dispose;
        sceneModel.addAudioPlayer(id: id, player: _player);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _player.handleAppLifecycleState(state);
  }

  @override
  void role(EventStateInfo value) {
    if (state == value.state) {
      _playSound();
    }
  }

  Future<void> _playSound() async {
    try {
      // 이전 백그라운드 작업들 정리
      _positionCheckTimer?.cancel();
      _positionCheckTimer = null;
      _hasStartedAutoFadeOut = false;

      // startPosition이 null이고 이전에 재생한 적이 있다면 resume 호출
      if (startPosition == null &&
          _hasPlayedBefore &&
          (_player.isPaused || !_player.isPlaying)) {
        // 현재 위치에서 재생 재개
        _player.setLoopMode(loop);
        _player.setVolume(initialVolume);
        await _player.resume();

        if (!loop && fadeOutDuration > Duration.zero) {
          _setupAutoFadeOut();
        }
        return; // 여기서 종료
      }

      // 오디오 로드 (해당 에셋이 로드되지 않은 경우만)
      if (!_player.isAssetLoaded(asset)) {
        await _player.loadAsset(asset);
      }

      // 루프 모드 설정
      _player.setLoopMode(loop);

      final shouldSeek = startPosition != null;
      final shouldResume = startPosition == null &&
          _hasPlayedBefore &&
          (_player.isPaused || !_player.isPlaying);

      if (shouldSeek) {
        // 명시적 위치 지정: seek 후 재생
        await _player.seek(startPosition!);
      }

      if (fadeInDuration > Duration.zero) {
        // 페이드인과 함께 재생
        if (shouldResume) {
          _player.fadeIn(
            duration: fadeInDuration,
            targetVolume: initialVolume,
          );
          await _player.resume(); // 일시정지된 위치에서 재개
        } else {
          _player.fadeIn(
            duration: fadeInDuration,
            targetVolume: initialVolume,
          );
          await _player.play(loop: loop, volume: 0.0);
        }
      } else {
        // 직접 재생
        if (shouldResume) {
          await _player.resume(); // 일시정지된 위치에서 재개
          _player.setVolume(initialVolume);
        } else {
          await _player.play(loop: loop, volume: initialVolume);
        }
      }

      if (!loop && fadeOutDuration > Duration.zero) {
        _setupAutoFadeOut();
      }

      // 재생 기록 업데이트
      _hasPlayedBefore = true;
    } catch (e) {
      // 오디오 재생 중 오류가 발생해도 앱이 중단되지 않도록 함
    }
  }

  /// 자동 fade out 설정
  /// 오디오 끝나기 fadeOutDuration 전부터 fade out 시작
  void _setupAutoFadeOut() {
    _positionCheckTimer?.cancel();

    _positionCheckTimer =
        Timer.periodic(const Duration(milliseconds: 100), (_) {
      final duration = _player.duration;
      final position = _player.position;

      if (duration != null && !_hasStartedAutoFadeOut) {
        final remaining = duration - position;
        if (remaining <= fadeOutDuration) {
          _hasStartedAutoFadeOut = true;
          _positionCheckTimer?.cancel();
          _player.fadeOut(
            duration: fadeOutDuration,
            stopAfterFade: true, // 재생 완료 후 pause로 위치 보존
          );
        }
      }
    });
  }

  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _positionCheckTimer?.cancel();

    // _player.dispose(); // SceneModel에서 플레이어의 생명주기를 관리하므로 여기서 dispose하지 않음
  }
}

/// 사운드 중지 클래스
///
/// EventState에 따라 오디오를 중지(pause)하는 Role
/// - 기존 플레이어를 참조하여 중지
/// - fade out 지원
/// - pause 사용으로 재생 위치 유지
///
/// 파라미터:
/// - id: 중지할 오디오 플레이어 식별자
/// - state: 중지를 트리거할 EventState
/// - fadeOutDuration: fade out 시간 (기본값: Duration.zero = 즉시 중지)
@RoleReflectable()
class StopSound extends Role<EventStateBehavior, EventStateInfo> {
  final String id;
  final EventState state;
  final Duration fadeOutDuration;

  AudioPlayerInterface? _player;

  StopSound({
    required this.id,
    required this.state,
    this.fadeOutDuration = Duration.zero,
  });

  @override
  void role(EventStateInfo value) {
    if (_player == null) {
      final existingPlayer = actor.controller.sceneModel.audioPlayer(id);
      if (existingPlayer != null && existingPlayer is AudioPlayerInterface) {
        _player = existingPlayer;
      }
    }

    if (state == value.state && _player != null) {
      _stopSound();
    }
  }

  void _stopSound() {
    if (_player != null) {
      _player!.fadeOut(
        duration: fadeOutDuration,
        stopAfterFade: true,
      );
    }
  }

  @override
  void dispose() {
    // 플레이어의 생명주기는 SceneModel에서 관리
  }
}

/// 볼륨 조절 클래스
///
/// EventState에 따라 오디오 볼륨을 조절하는 Role
/// - 기존 플레이어를 참조하여 볼륨 변경
/// - 부드러운 볼륨 전환 지원
/// - 현재 볼륨에서 목표 볼륨으로 fade
///
/// 파라미터:
/// - id: 볼륨을 조절할 오디오 플레이어 식별자
/// - state: 볼륨 조절을 트리거할 EventState
/// - volume: 목표 볼륨 0.0~1.0
/// - fadeDuration: 볼륨 전환 시간 (기본값: Duration.zero = 즉시 변경)
/// - fadeSteps: fade 단계 수 (기본값: 50)
@RoleReflectable()
class VolumeControl extends Role<EventStateBehavior, EventStateInfo> {
  final String id;
  final EventState state;
  final double volume;
  final Duration fadeDuration;
  final int fadeSteps;

  AudioPlayerInterface? _player;

  VolumeControl({
    required this.id,
    required this.state,
    required this.volume,
    this.fadeDuration = Duration.zero,
    this.fadeSteps = 50,
  }) : assert(volume >= 0.0 && volume <= 1.0,
            'Volume must be between 0.0 and 1.0');

  @override
  void role(EventStateInfo value) {
    if (_player == null) {
      final existingPlayer = actor.controller.sceneModel.audioPlayer(id);
      if (existingPlayer != null && existingPlayer is AudioPlayerInterface) {
        _player = existingPlayer;
      }
    }

    if (state == value.state && _player != null) {
      _adjustVolume();
    }
  }

  void _adjustVolume() {
    if (_player == null) return;

    if (fadeDuration <= Duration.zero) {
      _player!.setVolume(volume);
      return;
    }

    _player!.fadeTo(
      volume,
      fadeDuration,
      steps: fadeSteps,
    );
  }

  @override
  void dispose() {
    // 플레이어의 생명주기는 SceneModel에서 관리
  }
}
