import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class DoubleTo extends TypedSign {
  DoubleTo({
    required super.detector,
    required super.actionID,
  });

  @PlayerExport(returnType: double)
  RawSign<Detector, double> get value => RawSign(
        detector: detector,
        actionID: actionID,
      )..translator = DoubleTranslator(
          actionID: actionID,
        );

  @playerExport
  DoubleToEventStateInfo get toEventStateInfo => DoubleToEventStateInfo(
        RawSign(detector: detector, actionID: actionID),
        actionID: actionID,
      );
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class DoubleToEventStateInfo extends WithTranslator<EventStateInfo> {
  DoubleToEventStateInfo(super.sign, {required super.actionID});

  /// 비비기 누적 거리 감지
  /// rub 이동 거리의 누적 값이 maxSize 보다 클 경우
  /// EventState.end 발생
  ///

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'maxSize': double,
    },
  )
  RawSign<Detector, EventStateInfo> max({required double maxSize}) {
    return sign
      ..translator = DoubleToEventStateTranslator(
        actionID: actionID,
        maxSize: maxSize,
      );
  }
}
