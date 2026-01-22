import 'package:flutter/material.dart';
import 'package:gif/gif.dart';
import 'package:graphy/graphy.dart';

@ScenarioControllerReflectable()
abstract class GifScenarioController extends ScenarioController<GifController> {
  late final GifController gifController;

  @override
  void initialize(
    BuildContext context,
    GifController? gifController, {
    bool allowInitialActing = true,
    bool allowContinueActing = true,
    bool isInMultiActor = false,
  }) {
    if (gifController != null) {
      this.gifController = gifController;
    }

    super.initialize(
      context,
      gifController,
      allowInitialActing: allowInitialActing,
      allowContinueActing: allowInitialActing,
      isInMultiActor: isInMultiActor,
    );
  }
}

@ScenarioControllerReflectable()
@ScenarioControllerType('GifScenarioController')
class GifScenarioControllerInterface extends GifScenarioController {
  late Scenario Function() generator;

  @override
  Scenario create() {
    return generator();
  }
}
