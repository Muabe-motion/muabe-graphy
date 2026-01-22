import 'package:example/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class DoorOpen extends StatefulWidget {
  const DoorOpen({super.key});

  @override
  State<DoorOpen> createState() => _DoorOpenState();
}

class _DoorOpenState extends State<DoorOpen> {
  final door = DoorScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor(
              scenario: door,
              align: Alignment.centerRight,
              child: const EmptyChild(),
            ),
          ],
        ),
      ),
    );
  }
}

class DoorScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getX;
    final roles = Roles<double>().rotateHorizontal(maxDegree: 180).toList();

    final scenario = custom<double>(
      [sign],
      roles,
      min: 0,
      max: 360,
    );

    return scenario;
  }
}
