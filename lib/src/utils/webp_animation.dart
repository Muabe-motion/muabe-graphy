import 'dart:async';

import 'dart:ui' as ui;

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// How to auto start the WebP animation.
enum Autostart {
  /// Don't start.
  no,

  /// Run once everytime a new WebP is loaded.
  once,

  /// Loop playback.
  loop,
}

class WebPAnimation extends StatefulWidget {
  final String imagePath;
  final WebPController controller;
  final double? width;
  final double? height;
  final Autostart autostart;
  final Offset? position;
  final void Function()? onInit;

  const WebPAnimation({
    super.key,
    required this.imagePath,
    required this.controller,
    this.autostart = Autostart.no,
    this.width,
    this.height,
    this.position,
    this.onInit,
  });

  @override
  State<WebPAnimation> createState() => _WebPAnimationState();
}

class _WebPAnimationState extends State<WebPAnimation> {
  @override
  void initState() {
    super.initState();
    // ZIP에서 프레임 로드 → 첫 프레임 디코딩 → 애니메이션 준비가 완료되면 rebuild
    widget.controller.loadFromZip(widget.imagePath).then((_) {
      setState(() {});
      _autoStart();
      if (widget.onInit != null) {
        widget.onInit?.call();
      }
    });

    // 프레임이 준비될 때마다 위젯을 다시 렌더링
    widget.controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  void _autoStart() {
    if (mounted) {
      if (widget.autostart == Autostart.loop) {
        widget.controller.repeat();
      } else if (widget.autostart == Autostart.once) {
        widget.controller.play();
      } else {
        widget.controller.pause();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // 아직 frames 리스트가 초기화되지 않았으면 로딩 표시
    if (widget.controller.frames == null) {
      return const Center(child: CircularProgressIndicator());
    }

    // 현재 프레임 ui.Image를 가져옴
    final ui.Image? image = widget.controller.currentFrame;
    if (image == null) {
      // 디코딩이 아직 안 된 상태라면 빈 박스로 표시
      return const SizedBox.shrink();
    }

    return Positioned(
      left: widget.position?.dx,
      top: widget.position?.dy,
      child: RepaintBoundary(
        child: RawImage(
          image: image,
          width: widget.width,
          height: widget.height,
        ),
      ),
    );
  }

  @override
  void dispose() {
    widget.controller._init();
    widget.controller.removeListener(() {});
    super.dispose();
  }
}

class WebPController extends ChangeNotifier {
  List<Uint8List>? bytes; // ZIP에서 추출한 WebP 바이트 리스트
  List<ui.Image?>? frames; // 각 인덱스별로 디코딩된 ui.Image (null = 미디코딩)
  List<int>? durations; // 각 프레임 지속 시간(ms)

  int _currentIndex = 0; // 현재 재생 중인 프레임 인덱스
  bool _isPlaying = false; // 재생 중 플래그
  Timer? _timer; // 다음 프레임을 위한 Timer

  int _lastSeekRequest = -1; // 가장 최근 seek 요청 인덱스
  int _prefetchCount = 2; // 동적으로 조절될 사전 디코딩 프레임 수
  final int _cleanupThreshold = 5; // 일정 거리 이상 떨어진 프레임 해제 임계값

  // 디코딩 중복 방지를 위한 플래그
  bool _isDecoding = false;

  int get frameCount => bytes?.length ?? 0;
  int get currentIndex => _currentIndex;
  ui.Image? get currentFrame => frames?[_currentIndex];
  bool get isPlaying => _isPlaying;

  void _init() {
    pause();
    _timer?.cancel();
    _isPlaying = false;
    _isDecoding = false;
  }

  /// ZIP 자산에서 WebP 프레임 바이트를 읽고 리스트를 초기화합니다.
  Future<void> loadFromZip(String zipPath) async {
    // 1) ZIP 파일 로드
    final ByteData zipData = await rootBundle.load(zipPath);
    final Uint8List zipBytes = zipData.buffer.asUint8List();

    // 2) ZIP 아카이브 해제
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final List<Uint8List> tempBytes = [];

    // WebP 파일만 골라서 이름순 정렬
    final webpFiles = archive
        .where(
          (file) => file.isFile && file.name.toLowerCase().endsWith('.webp'),
        )
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));

    for (final file in webpFiles) {
      tempBytes.add(file.content);
    }

    bytes = tempBytes;
    frames = List<ui.Image?>.filled(bytes!.length, null);

    // 30fps 기준 → 약 33ms per frame
    durations = List<int>.filled(bytes!.length, 33);

    if (bytes!.isNotEmpty) {
      // 첫 프레임을 디코딩하며 소요 시간을 측정하여 _prefetchCount 계산
      final startTime = Stopwatch()..start();
      final firstImg = await _decodeFrameSync(bytes![0]);
      final decodeTime = startTime.elapsedMilliseconds;
      frames![0] = firstImg;

      // 디코딩 시간(decodeTime)에 기반해 적절한 prefetchCount 결정
      final estimatedFrames = (decodeTime / durations![0]).ceil();
      _prefetchCount = estimatedFrames + 1;
      if (_prefetchCount > bytes!.length) {
        _prefetchCount = bytes!.length;
      }

      // 첫 프레임 준비 완료
      notifyListeners();

      // 내부 인덱스 초기화 및 사전 디코딩 시작
      _currentIndex = 0;
      _lastSeekRequest = 0;
      _prefetchFollowingFrames();
    }
  }

  /// 메인(UI) 스레드에서 WebP 바이트를 즉시 디코딩합니다.
  Future<ui.Image> _decodeFrameSync(Uint8List data) {
    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(data, (ui.Image img) {
      completer.complete(img);
    });
    return completer.future;
  }

  /// 현재 인덱스에서 offset 만큼 떨어진 뒤쪽 프레임을 사전 디코딩합니다.
  void _prefetchFollowingFrames() {
    if (frames == null || bytes == null) return;
    for (int offset = 1; offset <= _prefetchCount; offset++) {
      final nextIndex = (_currentIndex + offset) % frames!.length;
      if (frames![nextIndex] != null || nextIndex == _lastSeekRequest) continue;
      _decodeFrameInBackground(nextIndex);
    }
  }

  /// “메인 스레드”에서만 동작하여, _decodeFrameSync를 호출하고
  /// 결과가 최신 요청과 일치하면 캐싱한 뒤 notifyListeners()를 호출합니다.
  Future<void> _decodeFrameInBackground(int decodingIndex) async {
    // 이미 디코딩 중이면 리턴
    if (_isDecoding) return;
    if (frames == null || bytes == null) return;

    // 이미 디코딩된 상태이면, 바로 currentIndex만 갱신
    if (frames![decodingIndex] != null) {
      _currentIndex = decodingIndex;
      notifyListeners();
      _cleanupOldFrames();
      _prefetchFollowingFrames();
      return;
    }

    _isDecoding = true;
    final img = await _decodeFrameSync(bytes![decodingIndex]);
    _isDecoding = false;

    // 인덱스가 최신 요청과 일치하면 캐싱 후 화면 갱신
    if (decodingIndex == _lastSeekRequest) {
      frames![decodingIndex] = img;
      _currentIndex = decodingIndex;
      notifyListeners();

      _cleanupOldFrames();
      _prefetchFollowingFrames();
    }
    // 그렇지 않으면 해당 디코딩 결과는 버립니다.
  }

  /// 재생 중에는 Timer를 돌려 프레임을 순환합니다.
  Future<void> _playNext([bool loop = false]) async {
    if (!_isPlaying || frames == null || bytes == null) return;

    _currentIndex = (_currentIndex + 1) % frames!.length;

    _lastSeekRequest = _currentIndex;

    if (frames![_currentIndex] == null) {
      _decodeFrameInBackground(_currentIndex);
    } else {
      notifyListeners();
      _cleanupOldFrames();
      _prefetchFollowingFrames();
    }

    if (!loop && _currentIndex == frames!.length - 1) {
      pause();
      return;
    }
    final delayMs = durations?[_currentIndex] ?? 33;
    _timer = Timer(Duration(milliseconds: delayMs), () {
      _playNext(loop);
    });
  }

  /// 재생 중에는 Timer를 돌려 프레임을 순환합니다.
  Future<void> _playPrev() async {
    if (!_isPlaying || frames == null || bytes == null) return;

    _currentIndex = (_currentIndex - 1) % frames!.length;

    _lastSeekRequest = _currentIndex;

    if (frames![_currentIndex] == null) {
      _decodeFrameInBackground(_currentIndex);
    } else {
      notifyListeners();
      _cleanupOldFrames();
      _prefetchFollowingFrames();
    }

    final delayMs = durations?[_currentIndex] ?? 33;
    _timer = Timer(Duration(milliseconds: delayMs), () {
      _playPrev();
    });
  }

  /// 애니메이션 재생을 시작합니다.
  Future<void> repeat() async {
    if (_isPlaying || bytes == null || frames == null) return;
    _isPlaying = true;

    if (frames![_currentIndex] == null) {
      _decodeFrameInBackground(_currentIndex);
    } else {
      notifyListeners();
      _cleanupOldFrames();
      _prefetchFollowingFrames();
    }

    _playNext(true);
  }

  Future<void> reverse() async {
    if (_isPlaying || bytes == null || frames == null) return;
    _isPlaying = true;

    if (frames![_currentIndex] == null) {
      _decodeFrameInBackground(_currentIndex);
    } else {
      notifyListeners();
      _cleanupOldFrames();
      _prefetchFollowingFrames();
    }

    _playPrev();
  }

  /// 애니메이션 재생을 시작합니다.
  Future<void> play() async {
    if (_isPlaying || bytes == null || frames == null) return;
    _isPlaying = true;

    if (frames![_currentIndex] == null) {
      _decodeFrameInBackground(_currentIndex);
    } else {
      notifyListeners();
      _cleanupOldFrames();
      _prefetchFollowingFrames();
    }
    _playNext();
  }

  /// 애니메이션을 일시정지합니다.
  void pause() {
    if (!_isPlaying) return;
    _isPlaying = false;

    _timer?.cancel();
  }

  /// 특정 프레임 인덱스로 즉시 이동 요청
  void seek(int index) {
    if (bytes == null || frames == null) return;
    final target = index.clamp(0, bytes!.length - 1);
    _lastSeekRequest = target;
    _decodeFrameInBackground(target);
  }

  /// 현재 인덱스와 충분히 멀리 떨어진 프레임만 해제합니다.
  void _cleanupOldFrames() {
    if (frames == null) return;
    final len = frames!.length;
    for (int i = 0; i < len; i++) {
      final distance = (i - _currentIndex).abs();
      final circDist = distance <= len / 2 ? distance : len - distance;
      if (circDist > _cleanupThreshold && frames![i] != null) {
        frames![i]!.dispose();
        frames![i] = null;
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
