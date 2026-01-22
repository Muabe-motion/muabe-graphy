import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/detector/listener.dart';
import 'package:graphy/src/quark/translator/translators.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class LightWatch extends DetectorListener<LightDetector> {
  LightWatch(super.detector);

  @override
  String get protocol => 'LightWatch';

  @PlayerExport(
    parameterTypes: {
      'id': String,
      'accumulate': bool,
      'reverse': bool,
    },
  )
  IntTo lux({
    bool accumulate = false,
    bool reverse = false,
    String id = '',
  }) {
    const functionProtocol = "Light::Int";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    detector.onLightEventCallbackListeners.putIfAbsent(
      actionID,
      () => (result) {
        detector.controller?.play(
          [
            IntAction(
              result,
              actionID: actionID,
            )..tally = accumulate,
          ],
        );

        return;
      },
    );

    return IntTo(detector: detector, actionID: actionID);
  }

  /// 입력 빛의 변화를 감지.
  /// 빛의 변화가 value 보다 클 때 EventState.end 발생
  ///
  /// moreThan=false(빛이 어두워지는 케이스 감지, default)
  ///
  /// moreThan=true(빛이 밝아지는 케이스 감지)
  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'value': double,
      'moreThan': bool,
    },
  )
  RawSign<Detector, EventStateInfo> change({
    String id = '',
    required double value,
    bool moreThan = false,
  }) {
    const functionProtocol = "Light::Event";
    var prevLux = 0;

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            null,
            null,
            id,
          );

    detector.onLightEventCallbackListeners.putIfAbsent(
      actionID,
      () => (event) {
        var diff = 0;

        if (moreThan) {
          diff = event - prevLux;
        } else {
          diff = prevLux - event;
        }

        prevLux = event;

        if (diff > value) {
          detector.controller?.play(
            [
              EventStateAction(
                EventStateInfo(
                  state: EventState.end,
                ),
                actionID: actionID,
              ),
            ],
          );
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
