import 'dart:async';
import 'dart:math';

import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/detector/listener.dart';
import 'package:graphy/src/quark/translator/direct_translator/event_state.translator.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class SoundListen extends DetectorListener<SoundDetector> {
  SoundListen(super.detector);

  @override
  String get protocol => 'SoundListen';

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'id': String,
      'limitDecibel': double,
      'duration': Duration,
    },
  )
  SoundEventTo interpolate({
    bool accumulate = false,
    bool reverse = false,
    String id = '',
    double limitDecibel = 80.0,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    const functionProtocol = "SoundEvent::Interpolate";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    double currentValue = 0;
    Timer? timer;

    final interpolator = _Interpolator(duration: duration);

    detector.onSoundEventCallbackListeners.putIfAbsent(
      actionID,
      () => (event) {
        final decibel = event.decibel < limitDecibel ? .0 : event.decibel;

        if (decibel == 0 && _isNearlyEqual(0, currentValue)) {
          return;
        }

        timer?.cancel();
        interpolator.reset(newStart: currentValue, newEnd: decibel);

        timer = Timer.periodic(
          const Duration(milliseconds: 16),
          (timer) {
            currentValue = interpolator.tick();
            if (_isNearlyEqual(currentValue, interpolator._endValue)) {
              timer.cancel();
            }

            detector.controller?.play([
              SoundEventAction(
                SoundEvent([], currentValue),
                actionID: actionID,
              )..tally = accumulate,
            ]);
          },
        );

        return;
      },
    );

    return SoundEventTo(detector: detector, actionID: actionID);
  }

  /// 소리 감지(데시벨)
  /// 입력 데시벨의 절대값이 targetDecibel보다 클경우
  /// EventState.end 발생
  ///

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'targetDecibel': double,
    },
  )
  RawSign<Detector, EventStateInfo> moreThan({
    String id = '',
    required double targetDecibel,
  }) {
    const String functionProtocol = 'EventState::MoreThan';

    final actionID =
        id.isNotEmpty ? id : getFullProtocol(functionProtocol, null, null, id);

    detector.onSoundEventCallbackListeners.putIfAbsent(
      actionID,
      () => (event) {
        if (event.decibel >= targetDecibel) {
          detector.controller?.play([
            EventStateAction(
              EventStateInfo(
                state: EventState.end,
              ),
              actionID: actionID,
            ),
          ]);
        }

        return;
      },
    );

    return RawSign(
      detector: detector,
      actionID: actionID,
    )..translator = EventStateTranslator(actionID: actionID);
  }

  /// 소리 변화량 감지(데시벨)
  /// 입력 소리의 크기 변화가 value보다 클 때 EventState.end 발생
  ///

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'value': double,
    },
  )
  RawSign<Detector, EventStateInfo> change({
    String id = '',
    required double value,
  }) {
    const String functionProtocol = 'EventState::Change';
    var prevDecibel = .0;

    final actionID =
        id.isNotEmpty ? id : getFullProtocol(functionProtocol, null, null, id);

    detector.onSoundEventCallbackListeners.putIfAbsent(
      actionID,
      () => (event) {
        final diff = event.decibel - prevDecibel;

        prevDecibel = event.decibel;

        if (diff > value) {
          detector.controller?.play([
            EventStateAction(
              EventStateInfo(
                state: EventState.end,
              ),
              actionID: actionID,
            ),
          ]);
        }

        return;
      },
    );

    return RawSign(
      detector: detector,
      actionID: actionID,
    )..translator = EventStateTranslator(actionID: actionID);
  }
}

bool _isNearlyEqual(double a, double b, [double epsilon = 0.1]) {
  return (a - b).abs() < epsilon;
}

/// 데시벨은 연속적인 데이터가 아니기 때문에 보간이 필요함.
/// 0db -> 100db로 갑자기 값이 튈 수 있음.
/// 이러한 경우 0 ~ 100 까지 사이에 연속적인 값을 만들어 Action을 Play
/// 연속 값을 실행하는 듯한 느낌을 줌.
/// 이때 연속 값을 생성하기 위한 클래스
class _Interpolator {
  double _startValue;
  double _endValue;
  Duration _elapsed = Duration.zero;
  late final Stopwatch _stopwatch;

  final Duration _duration;

  /// 외부에서 time 값을 누적해서 넣어줘야 함 (ex: 프레임당 duration)
  _Interpolator({
    double start = 0,
    double end = 0,
    Duration duration = const Duration(milliseconds: 500),
  })  : _startValue = start,
        _endValue = end,
        _duration = duration {
    _stopwatch = Stopwatch()..start();
  }

  /// 업데이트된 target으로 다시 초기화
  void reset({
    required double newStart,
    required double newEnd,
  }) {
    _startValue = newStart;
    _endValue = newEnd;
    _elapsed = Duration.zero;
    _stopwatch.reset();
  }

  double tick() {
    _elapsed = Duration(milliseconds: _stopwatch.elapsedMilliseconds);
    final rawT = (_elapsed.inMilliseconds / max(_duration.inMilliseconds, 1))
        .clamp(0.0, 1.0);

    final easedT = _easeOutExpo(rawT);

    return _lerp(_startValue, _endValue, easedT);
  }

  double _easeOutExpo(double t) {
    /// -10 이 가장 적당
    /// -100 정도 하면 뚝뚝 끊기며 움직임
    return t == 1.0 ? 1.0 : 1.0 - pow(2, -10 * t);
  }

  /// true면 보간 완료
  bool get isFinished => _elapsed >= _duration;

  double _lerp(double a, double b, double t) => a + (b - a) * t;
}
