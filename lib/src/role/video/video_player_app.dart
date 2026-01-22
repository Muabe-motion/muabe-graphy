import 'dart:async';

import 'package:flutter/material.dart';
import 'package:graphy/src/role/video/video_player.dart';
import 'package:graphy/src/scene.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

VideoPlayerController createVideoPlayer() {
  MediaKit.ensureInitialized();
  // media_kit_native_event_loop는 pubspec.yaml 추가만으로 자동 동작
  return VideoPlayerApp();
}

class VideoPlayerApp
    with WidgetsBindingObserver
    implements VideoPlayerController<ValueListenableBuilder<VideoController?>> {
  Player? _primaryPlayer; // 메인 Player (native_event_loop로 안정적)
  VideoController? _primaryController;
  Player? _secondaryPlayer; // 백그라운드 Player (미리 로딩용)
  VideoController? _secondaryController;
  bool _usingPrimary = true; // 현재 어떤 Player를 사용하는지
  final List<VoidCallback> _listeners = [];
  StreamSubscription<Duration>? _positionSubscription;
  bool _wasPlayingBeforeBackground = false;
  final ValueNotifier<VideoController?> _controllerNotifier =
      ValueNotifier<VideoController?>(null);
  bool _isTransitioning = false;

  VideoSourceType? _sourceType;

  @override
  List<String> playList = [];

  @override
  Duration get position => _activePlayer?.state.position ?? Duration.zero;

  @override
  Duration get duration => _activePlayer?.state.duration ?? Duration.zero;

  @override
  bool get isReady => _activeController != null;

  @override
  bool get isTransitioning => _isTransitioning;

  @override
  double get aspectRatio {
    final width = _activePlayer?.state.width ?? 0;
    final height = _activePlayer?.state.height ?? 0;
    return height > 0 ? width / height : 1.0;
  }

  @override
  Size get size {
    final width = _activePlayer?.state.width ?? 0;
    final height = _activePlayer?.state.height ?? 0;
    return Size(width.toDouble(), height.toDouble());
  }

  /// 현재 재생 중인지 확인
  bool get isPlaying => _activePlayer?.state.playing ?? false;

  /// 현재 활성 Player 반환
  Player? get _activePlayer =>
      _usingPrimary ? _primaryPlayer : _secondaryPlayer;

  /// 현재 활성 Controller 반환
  VideoController? get _activeController =>
      _usingPrimary ? _primaryController : _secondaryController;

  /// 비활성 Player 반환 (미리 로딩용)
  Player? get _inactivePlayer =>
      _usingPrimary ? _secondaryPlayer : _primaryPlayer;

  /// 비활성 Controller 반환
  VideoController? get _inactiveController =>
      _usingPrimary ? _secondaryController : _primaryController;

  @override
  Future<void> loadAsset(List<String> playList, VideoSourceType type) async {
    _sourceType = type;
    this.playList = playList;

    WidgetsBinding.instance.addObserver(this);
    await _loadNewAsset(playList.first, type);
  }

  Future<void> _loadNewAsset(String assetPath, VideoSourceType type) async {
    // 두 개의 Player 초기화 (native_event_loop로 안전)
    _primaryPlayer = Player();
    _primaryController = VideoController(_primaryPlayer!);
    _secondaryPlayer = Player(); // 미리 로딩용
    _secondaryController = VideoController(_secondaryPlayer!);

    _usingPrimary = true; // Primary로 시작

    if (type == VideoSourceType.network || type == VideoSourceType.file) {
      await _primaryPlayer!.open(Media(assetPath), play: false);
    } else {
      await _primaryPlayer!.open(Media('asset://$assetPath'), play: false);
    }

    await _waitForVideoMetadata();
    _controllerNotifier.value = _primaryController;
  }

  Future<void> _waitForVideoMetadata() async {
    await Future.wait([
      _waitForVideoDimensions(),
      _waitForVideoDuration(),
    ]);
  }

  Future<void> _waitForVideoDimensions() async {
    // Poll state directly since position stream doesn't update when paused
    const pollInterval = Duration(milliseconds: 50);
    const timeout = Duration(seconds: 10);
    final stopwatch = Stopwatch()..start();

    while (stopwatch.elapsed < timeout) {
      final width = _activePlayer!.state.width;
      final height = _activePlayer!.state.height;

      if (width != null && height != null && width > 0 && height > 0) {
        return;
      }

      await Future.delayed(pollInterval);
    }

    throw Exception('Video dimensions loading timed out after 10 seconds');
  }

  Future<void> _waitForVideoDuration() async {
    final completer = Completer<void>();
    late StreamSubscription<Duration> durationSubscription;

    durationSubscription =
        _activePlayer!.stream.duration.listen((Duration duration) {
      if (duration > Duration.zero && !completer.isCompleted) {
        completer.complete();
      }
    });

    try {
      await completer.future.timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw Exception('Video duration loading timed out after 10 seconds');
    } finally {
      await durationSubscription.cancel();
    }
  }

  @override
  ValueListenableBuilder<VideoController?> videoPlayer() {
    return ValueListenableBuilder<VideoController?>(
      valueListenable: controllerNotifier,
      builder: (context, controller, child) {
        if (controller == null) return Container();
        return Video(
          controller: controller,
          controls: NoVideoControls as VideoControlsBuilder?,
        );
      },
    );
  }

  /// Controller 변경을 감지할 수 있는 ValueNotifier
  @override
  ValueNotifier<VideoController?> get controllerNotifier => _controllerNotifier;

  @override
  Future<void> play() async {
    await _activePlayer?.play();
  }

  @override
  Future<void> pause() async {
    await _activePlayer?.pause();
  }

  @override
  Future<void> seekTo(Duration position) async {
    await _activePlayer?.seek(position);
  }

  @override
  void addListener(VoidCallback listener) {
    _listeners.add(listener);
    if (_activePlayer != null && _positionSubscription == null) {
      _positionSubscription = _activePlayer!.stream.position.listen((_) {
        for (final listener in List<VoidCallback>.from(_listeners)) {
          listener();
        }
      });
    }
  }

  @override
  void removeListener(VoidCallback listener) {
    _listeners.remove(listener);

    if (_listeners.isEmpty) {
      _positionSubscription?.cancel();
      _positionSubscription = null;
    }
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    await _primaryPlayer?.dispose();
    await _secondaryPlayer?.dispose();
    _controllerNotifier.dispose();
  }

  /// 앱 라이프사이클 상태 변경 처리
  ///
  ///
  @override
  void handleAppLifecycleState(AppLifecycleState state) {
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
      dispose();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    handleAppLifecycleState(state);
    super.didChangeAppLifecycleState(state);
  }

  @override
  Future<void> changeAsset(String assetPath) async {
    if (_sourceType == null) {
      throw UnsupportedError('Call loadAsset() first!');
    }

    // 전환 중 중복 호출 방지
    if (_isTransitioning) return;
    _isTransitioning = true;

    try {
      // 새로운 비디오를 백그라운드에서 준비
      await _prepareNextVideo(assetPath, _sourceType!);

      // 현재 재생 상태 저장
      final wasPlaying = isPlaying;

      // 재생 상태 복원 (필요시)
      if (wasPlaying) {
        await play();
      }
    } finally {
      _isTransitioning = false;
    }
  }

  Future<void> _prepareNextVideo(String assetPath, VideoSourceType type) async {
    // 비활성 Player에서 백그라운드 로딩 (native_event_loop 덕분에 안전!)

    final nextPlayer = _inactivePlayer!;

    // 백그라운드에서 다음 비디오 로딩 (현재 비디오 중단 없음!)
    if (type == VideoSourceType.network || type == VideoSourceType.file) {
      await nextPlayer.open(Media(assetPath), play: false);
    } else {
      await nextPlayer.open(Media('asset://$assetPath'), play: false);
    }

    // 백그라운드 Player의 메타데이터 대기
    await _waitForBackgroundVideoDimensions(nextPlayer);

    // 이제 seek가 완료된 상태로 UI 전환 (원하는 위치에서 바로 표시!)
    _usingPrimary = !_usingPrimary;
    _controllerNotifier.value = _activeController;
    await _inactivePlayer?.pause();

    // Position subscription 업데이트
    await _updatePositionSubscription();
  }

  /// 백그라운드 Player의 메타데이터 로딩 대기
  Future<void> _waitForBackgroundVideoDimensions(Player player) async {
    const pollInterval = Duration(milliseconds: 50);
    const timeout = Duration(seconds: 10);
    final stopwatch = Stopwatch()..start();

    while (stopwatch.elapsed < timeout) {
      final width = player.state.width;
      final height = player.state.height;

      if (width != null && height != null && width > 0 && height > 0) {
        return;
      }

      await Future.delayed(pollInterval);
    }

    throw Exception(
        'Background video dimensions loading timed out after 10 seconds');
  }

  /// Position subscription을 현재 활성 Player로 업데이트
  Future<void> _updatePositionSubscription() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;

    if (_listeners.isNotEmpty && _activePlayer != null) {
      _positionSubscription = _activePlayer!.stream.position.listen((_) {
        for (final listener in List<VoidCallback>.from(_listeners)) {
          listener();
        }
      });
    }
  }

  @override
  String id = '';
}
