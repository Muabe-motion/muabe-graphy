import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

@ScenarioControllerReflectable()
abstract class TransparentVideoScenarioController
    extends ScenarioController<TransparentVideoPlayerController> {
  late final TransparentVideoPlayerController controller;

  @override
  void initialize(
    BuildContext context,
    TransparentVideoPlayerController? controller, {
    bool allowInitialActing = true,
    bool allowContinueActing = true,
    bool isInMultiActor = false,
  }) {
    if (controller == null) {
      throw ArgumentError(
        'TransparentVideoScenarioController must need TransparentVideoPlayerController!',
      );
    }

    this.controller = controller;

    super.initialize(
      context,
      controller,
      allowInitialActing: allowInitialActing,
      allowContinueActing: allowInitialActing,
      isInMultiActor: isInMultiActor,
    );
  }
}

@ScenarioControllerReflectable()
@ScenarioControllerType('TransparentVideoScenarioController')
class TransparentVideoScenarioControllerInterface
    extends TransparentVideoScenarioController {
  late Scenario Function() generator;

  @override
  Scenario create() {
    return generator();
  }
}
