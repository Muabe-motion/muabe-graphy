import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

@ScenarioControllerReflectable()
abstract class WebPScenarioController
    extends ScenarioController<WebPController> {
  late final WebPController webPController;
  late AnimationControllerDetector animationControllerDetector;

  @override
  void dispose() {
    if (listener != null) {
      webPController.removeListener(listener!);
    }
    super.dispose();
  }

  @override
  void initialize(
    BuildContext context,
    WebPController? webPController, {
    bool allowInitialActing = true,
    bool allowContinueActing = true,
    bool isInMultiActor = false,
  }) {
    if (webPController == null) {
      throw ArgumentError(
        'WebPScenarioController must need WebPController!',
      );
    }
    this.webPController = webPController;

    animationControllerDetector = AnimationControllerDetector(
      webPController: webPController,
    );

    super.initialize(
      context,
      webPController,
      allowInitialActing: allowInitialActing,
      allowContinueActing: allowInitialActing,
      isInMultiActor: isInMultiActor,
    );
  }
}
