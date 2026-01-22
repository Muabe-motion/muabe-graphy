import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/detector/listener.dart';
import 'package:graphy/src/model/scene.model.dart';
import 'package:graphy/src/quark/translator/translators.dart';
import 'package:provider/provider.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class TouchStart extends DetectorListener<DragGestureDetector> {
  final BuildContext context;

  TouchStart(
    super.detector, {
    required this.context,
  });

  @override
  String get protocol => 'TouchStart';

  /// 터치의 위치 절대값
  ///
  /// Scale에 따른 보정

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'id': String,
    },
  )
  OffsetTo position({
    bool accumulate = false,
    bool reverse = false,
    String id = '',
  }) {
    const String functionProtocol = "Offset::Position";
    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onStartListeners.putIfAbsent(
      actionID,
      () => (details) {
        final sceneModel = context.read<SceneModel>();

        final correctedValue = Offset(
          details.focalPoint.dx * 1 / sceneModel.scaleX,
          details.focalPoint.dy * 1 / sceneModel.scaleY,
        );

        return OffsetAction(
          correctedValue,
          actionID: actionID,
        )..tally = accumulate;
      },
    );

    return OffsetTo(actionID: actionID, detector: detector);
  }

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
    },
  )
  RawSign<Detector, EventStateInfo> event({
    String id = '',
  }) {
    const String functionProtocol = "EventState::Event";
    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            null,
            null,
            id,
          );

    detector.onStartListeners.putIfAbsent(
      actionID,
      () => (_) {
        return EventStateAction(
          EventStateInfo(
            state: EventState.start,
          ),
          actionID: actionID,
        );
      },
    );

    return RawSign(
      detector: detector,
      actionID: actionID,
    )..translator = EventStateTranslator(
        actionID: actionID,
      );
  }
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class DragMove extends DetectorListener<DragGestureDetector> {
  final BuildContext context;

  DragMove(
    super.detector, {
    required this.context,
  });

  @override
  String get protocol => 'DragMove';

  Offset? _prevPosition;

  /// 터치의 위치 절대값
  /// Scale에 따른 보정

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'id': String,
    },
  )
  OffsetTo position({
    bool accumulate = false,
    bool reverse = false,
    String id = '',
  }) {
    const functionProtocol = "Offset::Position";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onUpadateListeners.putIfAbsent(
      actionID,
      () => (details) {
        final sceneModel = context.read<SceneModel>();

        final correctedValue = Offset(
          details.focalPoint.dx * 1 / sceneModel.scaleX,
          details.focalPoint.dy * 1 / sceneModel.scaleY,
        );

        return OffsetAction(
          correctedValue,
          actionID: actionID,
        )..tally = accumulate;
      },
    );

    return OffsetTo(actionID: actionID, detector: detector);
  }

  /// 터치 위치 변화값 기반의 문지르기 Gesture
  /// Scale에 따른 보정

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'id': String,
    },
  )
  DoubleTo rub({
    bool accumulate = true,
    bool reverse = false,
    String id = '',
  }) {
    const functionProtocol = "Double::Rub";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onUpadateListeners.putIfAbsent(
      actionID,
      () => (details) {
        final Offset? value = detector.caculateDetla(details);

        if (value != null) {
          final sceneModel = context.read<SceneModel>();

          final correctedValue = Offset(
            value.dx * 1 / sceneModel.scaleX,
            value.dy * 1 / sceneModel.scaleY,
          );

          return DoubleAction(
            correctedValue.distance,
            actionID: actionID,
          )..tally = accumulate;
        }

        return null;
      },
    );

    return DoubleTo(actionID: actionID, detector: detector);
  }

  /// 터치의 위치 변화값,
  /// Scale에 따른 보정

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'id': String,
    },
  )
  DeltaTo delta({
    bool accumulate = true,
    bool reverse = false,
    String id = '',
  }) {
    const functionProtocol = "Offset::Delta";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onUpadateListeners.putIfAbsent(
      actionID,
      () => (details) {
        final Offset? value = detector.caculateDetla(details);
        final sceneModel = context.read<SceneModel>();

        if (value == null) {
          return null;
        }

        final correctedValue = Offset(
          value.dx * 1 / sceneModel.scaleX,
          value.dy * 1 / sceneModel.scaleY,
        );

        return OffsetAction(
          reverse ? -correctedValue : correctedValue,
          actionID: actionID,
        )..tally = accumulate;
      },
    );

    return DeltaTo(actionID: actionID, detector: detector);
  }

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'center': Offset,
      'id': String,
    },
  )
  DoubleTo rotate({
    bool accumulate = true,
    bool reverse = false,
    Offset? center,
    String id = '',
  }) {
    const functionProtocol = "Double::Rotate";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onUpadateListeners.putIfAbsent(
      actionID,
      () => (details) {
        /// center 값이 넘어 오지 않았을 경우
        /// 화면에서 위젯의 위치, 크기를 고려하여 위젯의 정중앙 값을 center로 세팅
        if (center == null) {
          final box = context.findRenderObject() as RenderBox?;

          if (box != null) {
            center = Offset(
              box.localToGlobal(Offset.zero).dx + box.size.width / 2,
              box.localToGlobal(Offset.zero).dy + box.size.height / 2,
            );
          }
        }
        _prevPosition ??= center;

        final degree = _calculateAngleChange(
          center: center!,
          prev: _prevPosition!,
          current: details.focalPoint,
        );
        _prevPosition = details.focalPoint;

        return DoubleAction(
          reverse ? -degree : degree,
          actionID: actionID,
        );
      },
    );

    detector.onEndListeners.putIfAbsent(
      actionID,
      () => (_) {
        _prevPosition = center;

        return null;
      },
    );

    return DoubleTo(
      actionID: actionID,
      detector: detector,
    );
  }

  double _calculateAngleChange({
    required Offset center,
    required Offset prev,
    required Offset current,
  }) {
    // 중심점을 기준으로 벡터 계산
    final Offset vectorA = prev - center;
    final Offset vectorB = current - center;

    // 벡터 정규화 (크기를 1로 만들기)
    final Offset normalizedA = vectorA / vectorA.distance;
    final Offset normalizedB = vectorB / vectorB.distance;

    // 내적(dot product) 계산
    final double dotProduct =
        normalizedA.dx * normalizedB.dx + normalizedA.dy * normalizedB.dy;

    // 외적(cross product) 계산
    final double crossProduct =
        normalizedA.dx * normalizedB.dy - normalizedA.dy * normalizedB.dx;

    // 각도 계산 (라디안 단위)
    double angleInRadians =
        math.acos(dotProduct.clamp(-1.0, 1.0)); // acos의 입력값은 -1~1 사이여야 함

    // 외적의 부호로 시계/반시계 방향 결정
    if (crossProduct < 0) {
      angleInRadians = -angleInRadians;
    }

    // 라디안을 도(degree)로 변환
    return angleInRadians * (180 / math.pi);
  }
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class TouchEnd extends DetectorListener<DragGestureDetector> {
  TouchEnd(super.detector);

  @override
  String get protocol => 'TouchEnd';

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
    },
  )
  RawSign<Detector, EventStateInfo> event({
    String id = '',
  }) {
    const String functionProtocol = "EventState::Event";
    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            null,
            null,
            id,
          );

    detector.onEndListeners.putIfAbsent(
      actionID,
      () => (_) {
        return EventStateAction(
          EventStateInfo(
            state: EventState.end,
          ),
          actionID: actionID,
        );
      },
    );

    return RawSign(
      detector: detector,
      actionID: actionID,
    )..translator = EventStateTranslator(actionID: actionID);
  }
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class Pinch extends DetectorListener<DragGestureDetector> {
  Pinch(super.detector);

  @override
  String get protocol => 'Pinch';

  double _prevScale = 1;
  double _lastRotation = 0;

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'id': String,
    },
  )
  DoubleTo scale({
    bool accumulate = true,
    bool reverse = false,
    String id = '',
  }) {
    const functionProtocol = "Double::Scale";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onUpadateListeners.putIfAbsent(
      actionID,
      () => (details) {
        if (details.pointerCount != 2) {
          return null;
        }

        /// Scale의 경우 커질 때는 1 ~ N 으로 커짐. ex) 100px -> 400px : 4배 => scale 4
        /// 반대로 작아질 때는 1 ~ 0.xx 로 작아짐 ex) 400px -> 100px : 1/4배 => scale 0.25
        /// 이것을 기존 방식대로, scale 값 연산을 하게 되면 커짐, 작아짐 사이에 불균형 발생
        /// 로그 연산자를 취하게 되면 1을 기준으로 Scale 값을 보정할 수 있음
        /// 로그 그래프가 x > 1 인 부분에선 완만하게, x <1 인 부분에선 급격하게 꺾이기 때문에!
        final current = math.log(details.scale) - math.log(_prevScale);
        _prevScale = details.scale;

        return DoubleAction(
          current,
          actionID: actionID,
        )..tally = accumulate;
      },
    );

    detector.onEndListeners.putIfAbsent(
      actionID,
      () => (_) {
        _prevScale = 1;
        return null;
      },
    );

    return DoubleTo(actionID: actionID, detector: detector);
  }

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'reverse': bool,
      'id': String,
    },
  )
  DoubleTo rotate({
    bool accumulate = true,
    bool reverse = false,
    String id = '',
  }) {
    const functionProtocol = "Double::Rotate";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onUpadateListeners.putIfAbsent(
      actionID,
      () => (details) {
        final double currentRotation = details.rotation;

        // 이전 프레임과 현재 프레임 간의 rotation 차이 계산
        double deltaRotation = currentRotation - _lastRotation;
        // 현재 rotation 값을 저장
        _lastRotation = currentRotation;

        // 래핑(wrapping) 보정
        if (deltaRotation > math.pi) {
          deltaRotation -= 2 * math.pi;
        } else if (deltaRotation < -math.pi) {
          deltaRotation += 2 * math.pi;
        }

        return DoubleAction(
          reverse
              ? -_radianToDegree(deltaRotation)
              : _radianToDegree(deltaRotation),
          actionID: actionID,
        );
      },
    );

    detector.onEndListeners.putIfAbsent(
      actionID,
      () => (_) {
        _lastRotation = 0;
        return null;
      },
    );

    return DoubleTo(actionID: actionID, detector: detector);
  }

  double _radianToDegree(double radian) {
    return radian * (180 / math.pi);
  }
}
