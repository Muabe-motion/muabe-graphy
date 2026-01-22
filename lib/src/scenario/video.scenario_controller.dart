import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

@ScenarioControllerReflectable()
abstract class VideoScenarioController
    extends ScenarioController<VideoPlayerController> {
  late final VideoPlayerController videoController;
  late VideoPlayerDetector videoPlayerDetector;

  @override
  void initialize(
    BuildContext context,
    VideoPlayerController? videoController, {
    bool allowInitialActing = true,
    bool allowContinueActing = true,
    bool isInMultiActor = false,
  }) {
    if (videoController == null) {
      throw ArgumentError(
        'VideoScenarioController must need VideoPlayerController!',
      );
    }

    this.videoController = videoController;
    videoPlayerDetector =
        VideoPlayerDetector(videoPlayerController: videoController);

    super.initialize(
      context,
      videoController,
      allowInitialActing: allowInitialActing,
      allowContinueActing: allowInitialActing,
      isInMultiActor: isInMultiActor,
    );
  }
}

@ScenarioControllerReflectable()
@ScenarioControllerType('VideoScenarioController')
class VideoScenarioControllerInterface extends VideoScenarioController {
  late Scenario Function() generator;

  @override
  Scenario create() {
    return generator();
  }
}
