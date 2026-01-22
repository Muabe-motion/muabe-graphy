import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;
import 'package:flutter/scheduler.dart';
import 'package:async/async.dart';

class AnimatedWebPImage extends StatefulWidget {
  final String assetPath;
  final bool autoPlay;
  final double? width;
  final double? height;
  final BoxFit fit;
  final VoidCallback? onFrameChanged;

  const AnimatedWebPImage({
    Key? key,
    required this.assetPath,
    this.autoPlay = true,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.onFrameChanged,
  }) : super(key: key);

  @override
  State<AnimatedWebPImage> createState() => _AnimatedWebPImageState();
}

class _AnimatedWebPImageState extends State<AnimatedWebPImage>
    with SingleTickerProviderStateMixin {
  ui.Image? _image;
  ui.Codec? _codec;
  int _frameCount = 0;
  int _currentFrameIndex = 0;
  bool _isLoading = true;
  bool _isPlaying = false;
  Ticker? _ticker;
  int _previousTick = 0;
  int _accumulated = 0;
  int? _frameDuration;
  DateTime? startTime;
  DateTime? endTime;

  int val = 1;

  // 프레임 정보를 저장할 리스트
  final List<ui.FrameInfo> _frames = [];

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final ByteData data = await rootBundle.load(widget.assetPath);
      _codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      _frameCount = _codec!.frameCount;

      // 모든 프레임 로드
      // await _loadAllFrames();
      // await _loadEvenFrames(1);
      // await _loadEvenFrames(2);
      await _loadEvenFrames(val);

      // if (mounted) {
      //   setState(() {
      //     _isLoading = false;
      //   });
      // }

      if (widget.autoPlay) {
        _startAnimation();
      }
    } catch (e) {
      print('Error loading WebP image: $e');
    }
  }

  Future<void> _loadAllFrames() async {
    startTime = DateTime.now();
    if (_codec == null) return;

    // 병렬 처리를 위한 Future 리스트
    final futures = <Future<ui.FrameInfo>>[];

    // 모든 프레임을 병렬로 로드
    for (int i = 0; i < _frameCount; i++) {
      futures.add(_codec!.getNextFrame());
    }

    // 모든 프레임이 로드될 때까지 대기
    final frames = await Future.wait(futures);

    // 로드된 프레임들을 _frames에 추가
    _frames.addAll(frames);

    // 첫 프레임 설정
    if (_frames.isNotEmpty) {
      _image = _frames[0].image;
      _frameDuration = _frames[0].duration.inMilliseconds;
      setState(() {});
    }

    print(
      'All Frames are Loaded completely ::: ${DateTime.now().difference(startTime!).inMilliseconds}',
    );
  }

  Future<void> _loadEvenFrames(int val) async {
    startTime = DateTime.now();

    if (_codec == null) return;

    // 병렬 처리를 위한 Future 리스트
    final futures = <Future<ui.FrameInfo>>[];

    // 모든 프레임을 병렬로 로드
    for (int i = 0; i < _frameCount; i++) {
      // var future = _codec!.getNextFrame().whenComplete(() {
      //   print('hi');
      // });

      // if (i % val == 0) {
      //   futures.add(future);
      // }

      // if (i % val == 0) {
      if (i > 206) {
        futures.add(_codec!.getNextFrame().whenComplete(() {
          print('hi');
        }));
      } else {
        // 스킵할 프레임은 빠르게 처리
        final test = CancelableOperation.fromFuture(_codec!.getNextFrame(),
            onCancel: () {
          print('오잉 캔슬인디');
        });
        test.then((_) {
          print('ssssss');
        });
        test.cancel();
        test.asStream().listen(((_) {
          print('여긴 스킵');
        }));
      }
    }

    _frameCount = futures.length;

    // 모든 프레임이 로드될 때까지 대기
    // final frames = await Future.wait(futures);

    // 로드된 프레임들을 _frames에 추가
    // _frames.addAll(frames);

    // 첫 프레임 설정
    if (_frames.isNotEmpty) {
      _image = _frames[0].image;
      _frameDuration = _frames[0].duration.inMilliseconds;
      setState(() {});
    }

    print(
      '${futures.length} Frames are Loaded completely ::: ${DateTime.now().difference(startTime!).inMilliseconds}',
    );
  }

  void _startAnimation() {
    if (_isPlaying) return;

    _isPlaying = true;
    _previousTick = 0;
    _accumulated = 0;

    _ticker = createTicker((elapsed) {
      _onTick(elapsed);
    })
      ..start();
  }

  void _stopAnimation() {
    _isPlaying = false;
    _ticker?.stop();
    _ticker?.dispose();
    _ticker = null;
  }

  void _onTick(Duration elapsed) async {
    if (!_isPlaying || _frames.isEmpty) return;

    final delta = elapsed.inMilliseconds - _previousTick;
    _previousTick = elapsed.inMilliseconds;
    _accumulated += delta;

    if (_frameDuration != null && _accumulated >= _frameDuration!) {
      if (mounted) {
        setState(() {
          _currentFrameIndex = (_currentFrameIndex + 1) % _frameCount;
          _image = _frames[_currentFrameIndex].image;
          _frameDuration =
              _frames[_currentFrameIndex].duration.inMilliseconds * val;
          _accumulated = 0;
        });
        widget.onFrameChanged?.call();
      }
    }
  }

  @override
  void dispose() {
    _stopAnimation();
    _image?.dispose();
    // 모든 프레임의 이미지 해제
    for (var frame in _frames) {
      frame.image.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_frames.isEmpty) {
      return SizedBox.shrink();
    }

    return Column(
      children: [
        RawImage(
          image: _frames[_currentFrameIndex].image,
          width: widget.width,
          height: widget.height,
          fit: widget.fit,
        ),
        Slider(
          value: _currentFrameIndex.toDouble(),
          min: 0,
          max: _frameCount.toDouble() - 1,
          onChanged: (newValue) {
            setState(() {
              _currentFrameIndex = newValue.round();
            });
          },
        )
      ],
    );
  }
}
