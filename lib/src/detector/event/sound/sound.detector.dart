import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/event/sound/sound.detector.listener.dart';
import 'package:graphy/src/detector/event/stream_manager/event_stream_manager.dart';
import 'package:graphy/src/detector/types/types.dart';
import 'package:quark/core/combination.dart';

@DetectorReflectable()
class SoundDetector extends EventDetectorType<SoundEvent> {
  final Map<
      String,
      ActionPlugin? Function(
        SoundEvent details,
      )> onSoundEventCallbackListeners = {};

  @override
  void Function(SoundEvent event) get callback => (event) {
        final List<ActionPlugin> actions = [];
        for (final listner in onSoundEventCallbackListeners.values) {
          final action = listner(event);

          if (action != null) {
            actions.add(action);
          }
        }

        controller?.play(actions);
      };

  @override
  EventStreamManager<SoundEvent> get eventStreamManager => SoundEventStream();

  @playerExport
  SoundListen get listen => SoundListen(this);
}
