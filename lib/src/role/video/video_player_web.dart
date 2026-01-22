import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:graphy/src/role/video/video_player.dart';
import 'package:graphy/src/scene/scenes.dart';
import 'package:video_player/video_player.dart' as video;

VideoPlayerController createVideoPlayer() {
  return VideoPlayerWeb();
}

class VideoPlayerWeb
    with
        WidgetsBindingObserver
    implements
        VideoPlayerController<
            ValueListenableBuilder<video.VideoPlayerController?>> {
  video.VideoPlayerController? _controller;
  video.VideoPlayerController? _nextController;
  bool _wasPlayingBeforeBackground = false;
  final ValueNotifier<video.VideoPlayerController?> _controllerNotifier =
      ValueNotifier<video.VideoPlayerController?>(null);
  bool _isTransitioning = false;

  VideoSourceType? _sourceType;

  @override
  List<String> playList = [];

  @override
  Duration get position => _controller?.value.position ?? Duration.zero;

  @override
  Duration get duration => _controller?.value.duration ?? Duration.zero;

  @override
  bool get isReady => _controller != null;

  @override
  bool get isTransitioning => _isTransitioning;

  @override
  double get aspectRatio => _controller?.value.aspectRatio ?? .0;

  @override
  Size get size => _controller?.value.size ?? Size.zero;

  /// 현재 재생 중인지 확인
  bool get isPlaying => _controller?.value.isPlaying ?? false;

  @override
  String id = '';

  @override
  Future<void> loadAsset(List<String> playList, VideoSourceType type) async {
    _sourceType = type;
    this.playList = playList;

    WidgetsBinding.instance.addObserver(this);
    await _loadNewAsset(playList.first, type);
  }

  Future<void> _loadNewAsset(String assetPath, VideoSourceType type) async {
    if (type == VideoSourceType.network) {
      _controller =
          video.VideoPlayerController.networkUrl(Uri.parse(assetPath));
    } else if (type == VideoSourceType.asset) {
      _controller = video.VideoPlayerController.asset(assetPath);
    } else {
      _controller = video.VideoPlayerController.file(File(assetPath));
    }

    await _controller?.initialize();

    // Web: Mute video to allow autoplay
    if (kIsWeb) {
      await _controller?.setVolume(0.0);
    }

    _controllerNotifier.value = _controller;
  }

  @override
  ValueListenableBuilder<video.VideoPlayerController?> videoPlayer() {
    return ValueListenableBuilder<video.VideoPlayerController?>(
      valueListenable: controllerNotifier,
      builder: (context, controller, child) {
        if (controller == null) return Container();
        return video.VideoPlayer(controller);
      },
    );
  }

  /// Controller 변경을 감지할 수 있는 ValueNotifier
  @override
  ValueNotifier<video.VideoPlayerController?> get controllerNotifier =>
      _controllerNotifier;

  @override
  Future<void> play() async {
    if (_controller == null) return;
    await _controller?.play();
  }

  @override
  Future<void> pause() async {
    await _controller?.pause();
  }

  @override
  Future<void> seekTo(Duration position) async {
    await _controller?.seekTo(position);
  }

  @override
  void addListener(VoidCallback listener) {
    _controller?.addListener(listener);
  }

  @override
  void removeListener(VoidCallback listener) {
    _controller?.removeListener(listener);
  }

  @override
  Future<void> dispose() async {
    WidgetsBinding.instance.removeObserver(this);
    await _controller?.dispose();
    await _nextController?.dispose();
    _controllerNotifier.dispose();
    _sourceType = null;
  }

  /// 앱 라이프사이클 상태 변경 처리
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

      // 원자적 교체
      await _swapToNextVideo();

      // 재생 상태 복원 (필요시)
      if (wasPlaying) {
        await play();
      }
    } finally {
      _isTransitioning = false;
    }
  }

  Future<void> _prepareNextVideo(String assetPath, VideoSourceType type) async {
    if (type == VideoSourceType.network) {
      _nextController =
          video.VideoPlayerController.networkUrl(Uri.parse(assetPath));
    } else if (type == VideoSourceType.asset) {
      _nextController = video.VideoPlayerController.asset(assetPath);
    } else {
      _nextController = video.VideoPlayerController.file(File(assetPath));
    }

    await _nextController?.initialize();
  }

  Future<void> _swapToNextVideo() async {
    // 원자적 교체
    final oldController = _controller;

    _controller = _nextController;

    _controllerNotifier.value = _controller;

    _nextController = null;

    // 이전 리소스는 나중에 정리
    if (oldController != null) {
      oldController.dispose().catchError((error) {
        // 이전 컨트롤러 dispose 실패는 무시
      });
    }
  }
}
