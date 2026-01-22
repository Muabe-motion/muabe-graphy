import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

/// 움직임을 포함하는 Offset과 관련된 Sign
@ScenarioControllerReflectable()
@DetectorReflectable()
class DeltaTo extends OffsetTo {
  DeltaTo({
    required super.actionID,
    required super.detector,
  });

  @playerExport
  DeltaToEventStateInfo get toEventStateInfo => DeltaToEventStateInfo(
        RawSign(
          detector: detector,
          actionID: actionID,
        ),
        actionID: actionID,
      );
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class DeltaToEventStateInfo extends WithTranslator<EventStateInfo> {
  DeltaToEventStateInfo(super.sign, {required super.actionID});

  @PlayerExport(returnType: EventStateInfo)
  RawSign<Detector, EventStateInfo> get right => sign
    ..translator = DeltaRightToEventStateTranslator(
      actionID: actionID,
    );

  @PlayerExport(returnType: EventStateInfo)
  RawSign<Detector, EventStateInfo> get left => sign
    ..translator = DeltaLeftToEventStateTranslator(
      actionID: actionID,
    );
}
