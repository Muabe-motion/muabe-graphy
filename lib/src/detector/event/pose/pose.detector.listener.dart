import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/detector/listener.dart';
import 'package:graphy/src/quark/translator/translators.dart';

/// TODO 리스너 내용 수정 필요
@ScenarioControllerReflectable()
@DetectorReflectable()
class PoseListen extends DetectorListener<GraphyPoseDetector> {
  PoseListen(super.detector);

  @override
  String get protocol => 'PoseListen';

  @PlayerExport(
    returnType: double,
    parameterTypes: {
      'id': String,
      'accumulate': bool,
      'reverse': bool,
    },
  )
  RawSign<Detector, double> move({
    bool accumulate = true,
    bool reverse = false,
    String id = '',
  }) {
    const String functionProtocol = "Double::Move";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            null,
            null,
            id,
          );

    var prevLeft = .0;
    var prevRight = .0;

    detector.onPoseEventCallbackListeners.putIfAbsent(
      actionID,
      () => (result) {
        if (result.landmarks.isNotEmpty) {
          final landmarks = result.landmarks;
          final left = landmarks[19].y;
          final right = landmarks[20].y;

          if (left > 1 || right > 1) return;

          if (prevRight == 0 || prevLeft == 0) {
            prevLeft = left;
            prevRight = right;
          }

          var leftDiff = (prevLeft - left).abs();
          var rightDiff = (prevRight - right).abs();

          prevLeft = left;
          prevRight = right;

          detector.controller?.play(
            [
              DoubleAction(
                actionID: actionID,
                leftDiff + rightDiff,
              )..tally = accumulate,
            ],
          );
        }
      },
    );

    return RawSign(
      detector: detector,
      actionID: actionID,
    )..translator = DoubleTranslator(
        actionID: actionID,
      );
  }
}
