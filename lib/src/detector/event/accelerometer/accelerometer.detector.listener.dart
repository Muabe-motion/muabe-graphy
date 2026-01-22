import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/listener.dart';

@ScenarioControllerReflectable()
@DetectorReflectable()
class AccelerometerMotion extends DetectorListener<AccelerometerDetector> {
  AccelerometerMotion(super.detector);

  @override
  String get protocol => 'AccelerometerMotion';

  @PlayerExport(
    parameterTypes: {
      'id': String,
      'accumulate': bool,
      'reverse': bool,
    },
  )
  AccelerometerEventTo delta({
    bool accumulate = true,
    bool reverse = false,
    String id = '',
  }) {
    const functionProtocol = "AccelerometerEvent::Delta";

    final actionID = id.isNotEmpty
        ? id
        : getFullProtocol(
            functionProtocol,
            accumulate,
            reverse,
            id,
          );

    super.detector.actionID = actionID;

    return AccelerometerEventTo(actionID: actionID, detector: detector);
  }
}
