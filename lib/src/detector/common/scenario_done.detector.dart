import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/quark/translator/translators.dart';
import 'package:quark/core/management/event_manager.dart';
import 'package:quark/muabe_quark.dart';

@DetectorReflectable()
class ScenarioDoneDetector extends Detector {
  var _actionID = 'Scenario::Done::Called';
  late Scenario _scenario;

  @override
  void init(ScenarioController controller) {
    super.controller = controller;

    _scenario.eventManager.addStateEvent(
      _ScenarioStateEvent(
        controller: super.controller!,
        actionID: _actionID,
      ),
    );
  }

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'scenario': Scenario,
    },
  )
  RawSign<Detector, EventStateInfo> event({
    required Scenario scenario,
    String id = '',
  }) {
    _scenario = scenario;
    _actionID = id.isNotEmpty ? id : _actionID;

    return RawSign(
      detector: this,
      actionID: _actionID,
    )..translator = EventStateTranslator(actionID: _actionID);
  }
}

class _ScenarioStateEvent extends ElementStateEvent {
  final ScenarioController controller;
  final String actionID;

  _ScenarioStateEvent({
    required this.controller,
    required this.actionID,
  });

  @override
  void onDone(Element<Behavior> element) {
    element.clear();
    controller.play([
      EventStateAction(
        EventStateInfo(state: EventState.end),
        actionID: actionID,
      ),
    ]);
  }

  @override
  void onProgress(Element<Behavior> element) {
    // TODO: implement onProgress
  }

  @override
  void onReady(Element<Behavior> element) {
    // TODO: implement onReady
  }
}
