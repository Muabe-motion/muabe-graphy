import 'package:graphy/src/detector/event/stream_manager/event_stream_manager.dart';
import 'package:graphy_pose_detector_interface/graphy_pose_detector_interface.dart';

class PoseEventStreamManager extends EventStreamManager<PoseResult> {
  final PoseDetector detector;

  PoseEventStreamManager(this.detector);

  @override
  Stream<PoseResult> get stream => detector.getPoseResultsStream();
}
