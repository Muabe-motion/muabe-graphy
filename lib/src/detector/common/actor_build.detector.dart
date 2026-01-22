import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

/// Actor가 Build됨과 동시에 실행해야하는 시나리오를 위해
///
/// Actor가 Build 됐다는 EventStateAction을 모듈에 전달하기 위한 Detector
@DetectorReflectable()
class ActorBuildDetector extends Detector {
  var _actionID = 'Actor::Build::Detector';

  @override
  void init(ScenarioController controller) {
    super.controller = controller;

    controller.actorBuildCallback = () {
      if (!controller.isActorBuildCallbackCalled) {
        controller.isActorBuildCallbackCalled = true;
        Future.delayed(Duration.zero, () {
          controller.play([
            EventStateAction(
              EventStateInfo(state: EventState.start),
              actionID: _actionID,
            ),
          ]);
        });
      }
    };
  }

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
    },
  )
  RawSign<Detector, EventStateInfo> event({String id = ''}) {
    _actionID = id.isNotEmpty ? id : _actionID;

    return RawSign(
      detector: this,
      actionID: _actionID,
    )..translator = EventStateTranslator(
        actionID: _actionID,
      );
  }
}
