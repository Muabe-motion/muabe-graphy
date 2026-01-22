import 'dart:ui';

import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@DetectorReflectable()
class VideoPlayerDetector extends Detector {
  final VideoPlayerController videoPlayerController;

  final Map<String, VoidCallback> _listeners = {};

  VideoPlayerDetector({required this.videoPlayerController});

  final _actionID = 'Video::Play::Detector';
  bool _initialized = false;

  @override
  void init(ScenarioController controller) {
    super.controller = controller;

    if (!_initialized) {
      _initialized = true;

      videoPlayerController.controllerNotifier
          .addListener(_onControllerChanged);
    }
  }

  void _onControllerChanged() {
    if (videoPlayerController.controllerNotifier.value == null) return;

    // 등록된 모든 리스너들을 현재 controller에 다시 등록
    for (final listener in _listeners.values) {
      videoPlayerController.addListener(listener);
    }
  }

  /// VideoPlayerController의 재생이 종료됐을때 Action 발생
  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {'id': String},
  )
  RawSign<Detector, EventStateInfo> event({String id = ''}) {
    final actionID = id.isNotEmpty ? id : _actionID;

    void listener() {
      if (videoPlayerController.duration != Duration.zero &&
          videoPlayerController.position == videoPlayerController.duration &&
          videoPlayerController.id == actionID) {
        videoPlayerController.removeListener(listener);
        _listeners.remove(actionID);

        controller?.play([
          EventStateAction(
            EventStateInfo(
              state: EventState.end,
            ),
            actionID: actionID,
          ),
        ]);
      }
    }

    _listeners.putIfAbsent(actionID, () => listener);
    videoPlayerController.addListener(listener);

    return RawSign(
      detector: this,
      actionID: actionID,
    )..translator = EventStateTranslator(
        actionID: actionID,
      );
  }

  /// VideoPlayerController의 현재 재생 시간이
  ///
  /// Timing에 명시된 시간에 도달 시 Action 발생
  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'timing': double,
    },
  )
  RawSign<Detector, EventStateInfo> timing({
    String id = '',
    required double timing,
  }) {
    final actionID = id.isNotEmpty ? id : _actionID;

    void listener() {
      if (videoPlayerController.position.inMilliseconds >= timing &&
          videoPlayerController.id == actionID) {
        videoPlayerController.removeListener(listener);
        _listeners.remove(actionID);

        controller?.play([
          EventStateAction(
            EventStateInfo(
              state: EventState.end,
            ),
            actionID: actionID,
          ),
        ]);
      }
    }

    _listeners.putIfAbsent(actionID, () => listener);
    videoPlayerController.addListener(listener);

    return RawSign(
      detector: this,
      actionID: actionID,
    )..translator = EventStateTranslator(
        actionID: actionID,
      );
  }
}
