import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/event/pose/pose.detector.listener.dart';
import 'package:graphy/src/detector/event/stream_manager/event_stream_manager.dart';
import 'package:graphy/src/detector/types/types.dart';
import 'package:graphy_pose_detector_interface/graphy_pose_detector_interface.dart';
import 'package:graphy_pose_detector_web/pose_detector.dart' as web;
import 'package:graphy_pose_detector/pose_detector.dart' as mobile;

@DetectorReflectable()
class GraphyPoseDetector extends EventDetectorType<PoseResult> {
  static PoseDetector? _detector;

  static PoseDetector get _detectorInstance {
    if (_detector == null) {
      // kIsWeb을 사용한 명시적 플랫폼 분기
      if (kIsWeb) {
        _detector = web.PoseDetector() as PoseDetector;
      } else {
        _detector = mobile.PoseDetector() as PoseDetector;
      }
    }
    return _detector!;
  }

  final Map<
      String,
      void Function(
        PoseResult details,
      )> onPoseEventCallbackListeners = {};

  @override
  void Function(PoseResult event) get callback => (event) {
        for (final listner in onPoseEventCallbackListeners.values) {
          listner(event);
        }
      };

  @override
  void init(ScenarioController controller) {
    if ((_detectorInstance is web.PoseDetector) ||
        !(_detectorInstance as mobile.PoseDetector).isInitialized) {
      asyncInit(controller);
    }
  }

  Future<void> asyncInit(ScenarioController controller) async {
    await _detectorInstance.initialize();
    await _detectorInstance.startRealtimeDetection();

    super.init(controller);
  }

  @override
  EventStreamManager<PoseResult> get eventStreamManager =>
      PoseEventStreamManager(_detectorInstance);

  @playerExport
  PoseListen get pose => PoseListen(this);

  void dispose() {
    _detector?.dispose();
  }
}
