import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/event/accelerometer/accelerometer.detector.listener.dart';
import 'package:graphy/src/detector/event/stream_manager/event_stream_manager.dart';
import 'package:graphy/src/detector/types/types.dart';

import 'package:sensors_plus/sensors_plus.dart';

@DetectorReflectable()
class AccelerometerDetector extends EventDetectorType<AccelerometerEvent> {
  var actionID = '';

  @override
  void Function(AccelerometerEvent event) get callback => (event) {
        controller?.play(
          [
            AccelerometerEventAction(
              event,
              actionID: actionID,
            )
          ],
        );
      };

  @override
  EventStreamManager<AccelerometerEvent> get eventStreamManager =>
      AccelerometerEventStream();

  @playerExport
  AccelerometerMotion get motion => AccelerometerMotion(this);
}
