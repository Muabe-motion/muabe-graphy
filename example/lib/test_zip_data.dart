import 'dart:async';

import 'package:archive/archive_io.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui' as ui;

import 'package:flutter_animate/flutter_animate.dart';

class ZipDataTest extends StatefulWidget {
  final String zipPath;

  const ZipDataTest({super.key, required this.zipPath});

  @override
  State<ZipDataTest> createState() => _ZipDataTestState();
}

class _ZipDataTestState extends State<ZipDataTest>
    with SingleTickerProviderStateMixin {
  List<Uint8List>? bytes; // ZIP에서 추출한 WebP 바이트 리스트
  List<ui.Image?> frames = []; // 각 인덱스별로 디코딩된 ui.Image (null = 미디코딩)
  List<int>? durations; // 각 프레임 지속 시간(ms)
  double _currentIndex = 0;
  late AnimationController controller;

  @override
  void initState() {
    unZip();
    super.initState();
  }

  void unZip() async {
    final startTime = DateTime.now();
    print('START');
    final ByteData zipData = await rootBundle.load(widget.zipPath);
    final Uint8List zipBytes = zipData.buffer.asUint8List();

    final archive = ZipDecoder().decodeBytes(zipBytes);

    final images = archive
        .where(
          (file) => file.isFile && file.name.toLowerCase().endsWith('.png'),
        )
        .toList()
      ..sort(
        (a, b) => a.name.compareTo(b.name),
      );

    bytes = images.map((image) => image.content).toList();
    durations = List<int>.filled(bytes!.length, 33);

    print('디코딩 시작....${bytes?.length}장');

    final futures = bytes?.map((byte) => _decodeFrameSync(byte));
    frames = await Future.wait(futures!);

    print('END :: ${DateTime.now().difference(startTime).inMilliseconds}');
    setState(() {
      controller = AnimationController(vsync: this)
        ..duration = Duration(
          milliseconds: (bytes?.length ?? 0) * 33,
        )
        ..addListener(() {
          setState(() {
            _currentIndex = (frames.length - 1) * controller.value;
          });
        })
        ..forward()
        ..loop();
    });
  }

  Future<ui.Image> _decodeFrameSync(Uint8List data) {
    final completer = Completer<ui.Image>();

    ui.decodeImageFromList(data, (ui.Image img) {
      completer.complete(img);
    });
    return completer.future;
  }

  @override
  Widget build(BuildContext context) {
    if (frames.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          RawImage(
            image: frames[_currentIndex.toInt()],
          ),
          // Slider(
          //     value: _currentIndex,
          //     min: 0,
          //     max: frames.length.toDouble() - 1,
          //     onChanged: (val) {
          //       setState(
          //         () {
          //           _currentIndex = val;
          //         },
          //       );
          //     })
        ],
      ),
    );
  }
}
