import 'package:flutter/scheduler.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@DetectorReflectable()
class AnimationControllerDetector extends Detector {
  final WebPController webPController;

  AnimationControllerDetector({required this.webPController});

  var _actionID = 'Animation::Controller::Detector';

  @override
  void init(ScenarioController controller) {
    super.controller = controller;

    controller.listener = () {
      if (webPController.currentIndex == webPController.frameCount - 1) {
        SchedulerBinding.instance.addPostFrameCallback((_) {
          controller.play([
            EventStateAction(
              EventStateInfo(
                state: EventState.end,
              ),
              actionID: _actionID,
            ),
          ]);
        });
      }
    };

    webPController.addListener(controller.listener!);
  }

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
    },
  )
  RawSign<Detector, EventStateInfo> end({String id = ''}) {
    _actionID = id.isNotEmpty ? id : _actionID;

    return RawSign(
      detector: this,
      actionID: _actionID,
    )..translator = EventStateTranslator(
        actionID: _actionID,
      );
  }
}
