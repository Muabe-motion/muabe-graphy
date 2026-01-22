import 'dart:async';
import 'dart:typed_data';

import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/event/stream_manager/event_stream_manager.dart';
import 'package:record/record.dart';

class SoundEventStream extends EventStreamManager<SoundEvent> {
  final AudioRecorder _recorder = AudioRecorder();
  StreamController<SoundEvent>? _streamController;
  bool _isRecording = false;
  Timer? _watchdogTimer;

  @override
  Stream<SoundEvent> get stream {
    _streamController ??= StreamController<SoundEvent>.broadcast(
      onListen: _startRecording,
      onCancel: _stopRecording,
    );
    return _streamController!.stream;
  }

  Future<void> _startRecording() async {
    if (_isRecording) {
      return;
    }

    try {
      if (await _recorder.hasPermission()) {
        final stream = await _recorder.startStream(
          const RecordConfig(
            encoder: AudioEncoder.pcm16bits,
            sampleRate: 44100,
          ),
        );

        _isRecording = true;

        // 데이터 스트림 감시 타이머 시작
        _startWatchdog();

        stream.listen(
          (data) {
            // Convert Uint8List to List<double> for SoundEvent compatibility
            final samples = _convertToDoubleList(data);
            final event = SoundEvent(samples);
            _streamController?.add(event);

            // 워치독 타이머 리셋
            _resetWatchdog();
          },
          onError: (error) {
            _handleStreamError();
          },
          onDone: () {
            _isRecording = false;
            _stopWatchdog();
          },
        );
      } else {
        // No permission, emit empty sound event
        _streamController?.add(SoundEvent([], 0.0));
      }
    } catch (e) {
      // Error occurred, emit empty sound event
      _streamController?.add(SoundEvent([], 0.0));
      _isRecording = false;
    }
  }

  Future<void> _stopRecording() async {
    _stopWatchdog();

    try {
      if (_isRecording) {
        await _recorder.stop();
      }
    } catch (e) {
      // Ignore stop errors
    } finally {
      _isRecording = false;
    }
  }

  List<double> _convertToDoubleList(Uint8List data) {
    final samples = <double>[];
    for (int i = 0; i < data.length; i += 2) {
      if (i + 1 < data.length) {
        // Convert 16-bit PCM to double (-1.0 to 1.0)
        final int sample = data[i] | (data[i + 1] << 8);
        final int signedSample = sample > 32767 ? sample - 65536 : sample;
        samples.add(signedSample / 32768.0);
      }
    }
    return samples;
  }

  // 워치독 타이머 관련 메서드들
  void _startWatchdog() {
    _stopWatchdog();
    _watchdogTimer = Timer.periodic(const Duration(seconds: 3), (timer) {
      _restartStream();
    });
  }

  void _resetWatchdog() {
    _stopWatchdog();
    _startWatchdog();
  }

  void _stopWatchdog() {
    _watchdogTimer?.cancel();
    _watchdogTimer = null;
  }

  // 스트림 에러 처리
  void _handleStreamError() {
    _isRecording = false;
    _stopWatchdog();

    // 1초 후 재시작 시도
    Timer(const Duration(milliseconds: 500), () {
      _restartStream();
    });
  }

  // 스트림 재시작
  Future<void> _restartStream() async {
    if (_streamController?.hasListener == true) {
      await _stopRecording();
      await Future.delayed(const Duration(milliseconds: 500));
      await _startRecording();
    }
  }

  void dispose() {
    _stopWatchdog();
    _streamController?.close();
    _recorder.dispose();
  }
}

// class SoundEventStream extends EventStreamManager<SoundEvent> {
//   @override
//   Stream<SoundEvent> get stream =>
//       AudioStreamer().audioStream.map((buffer) => SoundEvent(buffer));
// }
