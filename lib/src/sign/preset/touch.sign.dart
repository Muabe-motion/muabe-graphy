import 'package:graphy/graphy.dart';

class TouchSign {
  final String actionID;
  final ScenarioController controller;

  TouchSign(
    this.controller, {
    this.actionID = '',
  });

  Roles<double> dragHorizontal({double? min, double? max}) {
    final detecor = controller.dragGestureDetector;
    final sign = detecor.move.delta();

    return Sign(
      detector: detecor,
      module: DragHorizontalModule(
        min: min,
        max: max,
        actionID: sign.actionID,
      ),
      roles: Roles<double>(controller),
      actionID: actionID,
    ).roles;
  }
}
