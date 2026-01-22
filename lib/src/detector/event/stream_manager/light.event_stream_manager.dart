import 'package:graphy/src/detector/event/stream_manager/event_stream_manager.dart';
import 'package:light/light.dart';

class LightEventStream extends EventStreamManager<int> {
  @override
  Stream<int> get stream => Light().lightSensorStream;
}
