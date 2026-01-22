import 'dart:async';

import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/detector/listener.dart';
import 'package:graphy/src/quark/translator/direct_translator/event_state.translator.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class LongPress extends DetectorListener<LongPressGestureDetector> {
  LongPress(super.detector);

  @override
  String get protocol => 'LongPress';

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
    },
  )
  RawSign<Detector, EventStateInfo> event({String id = ''}) {
    const String functionProtocol = 'EventState::Event';

    final actionID =
        id.isNotEmpty ? id : getFullProtocol(functionProtocol, null, null, id);

    detector.onLongPressListeners.putIfAbsent(
        actionID,
        () => (_) {
              return EventStateAction(
                EventStateInfo(state: EventState.start),
                actionID: actionID,
              );
            });

    return RawSign(
      detector: detector,
      actionID: actionID,
    )..translator = EventStateTranslator(actionID: actionID);
  }

  @PlayerExport(
    parameterTypes: {
      'accumulate': bool,
      'id': String,
    },
  )
  DoubleTo hold({bool accumulate = true, String id = ''}) {
    const functionProtocol = "Double::Hold";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(functionProtocol, accumulate, null, id);

    Timer? holdCallback;

    detector.onLongPressListeners.putIfAbsent(
        actionID,
        () => (controller) {
              holdCallback =
                  Timer.periodic(const Duration(milliseconds: 100), (timer) {
                controller?.play([DoubleAction(100, actionID: actionID)]);
              });

              return null;
            });

    detector.onLongPressUpListeners.putIfAbsent(
        actionID,
        () => (controller) {
              holdCallback?.cancel();

              return null;
            });

    return DoubleTo(actionID: actionID, detector: detector);
  }
}

@ScenarioControllerReflectable()
@DetectorReflectable()
class LongPressEnd extends DetectorListener<LongPressGestureDetector> {
  LongPressEnd(super.detector);

  @override
  String get protocol => 'LongPressEnd';

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
    },
  )
  RawSign<Detector, EventStateInfo> event({String id = ''}) {
    const String functionProtocol = "EventState::Event";
    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            null,
            null,
            id,
          );

    detector.onLongPressUpListeners.putIfAbsent(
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
