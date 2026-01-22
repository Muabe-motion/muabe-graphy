import 'package:graphy/graphy.dart';

class AccelerometerSign {
  final String actionID;
  final ScenarioController controller;

  AccelerometerSign(this.controller, {this.actionID = ''});

  Roles<double> accelerometerX({double? min, double? max}) {
    return Sign(
      detector: controller.accelerometerDetector,
      module: AccelerometerXModule(
        min: min,
        max: max,
      ),
      roles: Roles<double>(controller),
      actionID: actionID,
    ).roles;
  }
}
