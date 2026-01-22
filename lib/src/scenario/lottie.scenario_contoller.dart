import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

@ScenarioControllerReflectable()
abstract class LottieScenarioController
    extends ScenarioController<AnimationController> {
  late final AnimationController lottieController;

  @override
  void initialize(
    BuildContext context,
    AnimationController? lottieController, {
    bool allowInitialActing = true,
    bool allowContinueActing = true,
    bool isInMultiActor = false,
  }) {
    if (lottieController != null) {
      this.lottieController = lottieController;
    }

    super.initialize(
      context,
      lottieController,
      allowInitialActing: allowInitialActing,
      allowContinueActing: allowInitialActing,
      isInMultiActor: isInMultiActor,
    );
  }
}

@ScenarioControllerReflectable()
@ScenarioControllerType('LottieScenarioController')
class LottieScenarioControllerInterface extends LottieScenarioController {
  late Scenario Function() generator;

  @override
  Scenario create() {
    return generator();
  }
}
