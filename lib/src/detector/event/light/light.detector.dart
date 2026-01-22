import 'package:graphy/src/detector.dart';
import 'package:graphy/src/detector/event/light/light.detector.listener.dart';
import 'package:graphy/src/detector/event/stream_manager/event_stream_manager.dart';
import 'package:graphy/src/detector/types/event.detector_type.dart';
import 'package:quark/core/combination.dart';

@DetectorReflectable()
class LightDetector extends EventDetectorType<int> {
  final Map<
      String,
      ActionPlugin? Function(
        int details,
      )> onLightEventCallbackListeners = {};

  @override
  void Function(int event) get callback => (event) {
        final List<ActionPlugin> actions = [];
        for (final listner in onLightEventCallbackListeners.values) {
          final action = listner(event);

          if (action != null) {
            actions.add(action);
          }
        }

        controller?.play(actions);
      };

  @override
  EventStreamManager<int> get eventStreamManager => LightEventStream();

  @playerExport
  LightWatch get watch => LightWatch(this);
}
