import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/detector/listener.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class Tap extends DetectorListener<TapGestureDetector> {
  Tap(super.detector);

  @override
  String get protocol => 'Tap';

  EventState _toggle = EventState.start;

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
    },
  )
  RawSign<Detector, EventStateInfo> toggle({String id = ''}) {
    const String functionProtocol = "Bool::Toggle";
    final actionID =
        id.isNotEmpty ? id : getFullProtocol(functionProtocol, null, null, id);

    detector.onTapListeners.putIfAbsent(
      actionID,
      () => () {
        if (_toggle != EventState.start) {
          _toggle = EventState.start;
        } else {
          _toggle = EventState.end;
        }

        return EventStateAction(
          EventStateInfo(state: _toggle),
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

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'number': int,
      'max': int,
    },
  )
  RawSign<Detector, EventStateInfo> count({
    String id = '',
    int number = 1,
    int max = 1,
  }) {
    const String functionProtocol = "EventStateInfo::Count";
    final actionID =
        id.isNotEmpty ? id : getFullProtocol(functionProtocol, null, null, id);
    int count = 0;
    int maxCount = 0;

    detector.onTapUpListeners.putIfAbsent(
      actionID,
      () => (_) {
        count++;

        if (count % number == 0) {
          return EventStateAction(
            EventStateInfo(
              state: EventState.progress,
            ),
            actionID: actionID,
          );
        }

        return null;
      },
    );

    detector.onTapListeners.putIfAbsent(
      actionID,
      () => () {
        maxCount++;
        if (maxCount == max) {
          return EventStateAction(
            EventStateInfo(
              state: EventState.end,
            ),
            actionID: actionID,
          );
        }

        return null;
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
class TapUp extends DetectorListener<TapGestureDetector> {
  TapUp(super.detector);

  @override
  String get protocol => 'TapUp';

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

    detector.onTapUpListeners.putIfAbsent(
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
