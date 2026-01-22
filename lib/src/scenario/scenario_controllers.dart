// ignore_for_file: unreachable_from_main

import 'package:reflectable/reflectable.dart';

export 'gif.scenario_controller.dart';
export 'lottie.scenario_contoller.dart';
export 'scenario_controller.dart';
export 'scenario_controllers.reflectable.dart';
export 'transparent_video.scenario_controller.dart';
export 'video.scenario_controller.dart';
export 'webp.scenario_controller.dart';

class ScenarioControllerReflectable extends Reflectable {
  const ScenarioControllerReflectable()
      : super(
          invokingCapability,
          newInstanceCapability,
          declarationsCapability,
          metadataCapability,
          typeRelationsCapability,
        );
}

class ScenarioControllerType {
  final String controllerType;
  const ScenarioControllerType(this.controllerType);
}

const scenarioControllerReflectable = ScenarioControllerReflectable();

void main() {}
