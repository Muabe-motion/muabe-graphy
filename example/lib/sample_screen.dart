import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class SampleScreen extends StatefulWidget {
  const SampleScreen({super.key});

  @override
  State<SampleScreen> createState() => _SampleScreenState();
}

class _SampleScreenState extends State<SampleScreen> {
  final scenario = TestScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.image(
              scenario: scenario,
              width: 500,
              height: 200,
              asset: 'assets/images/car.png',
            )
          ],
        ),
      ),
    );
  }
}

class TestScenario extends ScenarioController {
  @override
  Scenario create() {
    final signHor = dragGestureDetector // Detector
        .move
        .delta() // Action
        .toDouble // Behavior(Module)
        .getX; // Translator

    final signVer = dragGestureDetector // Detector
        .move
        .delta() // Action
        .toDouble // Behavior(Module)
        .getY; // Translator

    final roleHor = Roles<double>().moveHorizontal().toList();
    final roleVer = Roles<double>().moveVertical().toList();

    /// X 축 방향 감지 + 회전
    final signRotate =
        dragGestureDetector.move.delta(id: 'right').toEventStateInfo.right;

    final rolesRotate = Roles<EventStateInfo>()
        .rotateHorizontal(start: 0, end: 180, state: EventState.start)
        .toList();

    final rotate = custom<EventStateInfo>(
      [signRotate],
      rolesRotate,
      max: EventStateInfo(state: EventState.start),
    );

    final signRotateLeft =
        dragGestureDetector.move.delta(id: 'left').toEventStateInfo.left;

    final rolesRotateLeft = Roles<EventStateInfo>()
        .rotateHorizontal(start: 180, end: 0, state: EventState.start)
        .toList();

    final rotateLeft = custom<EventStateInfo>(
      [signRotateLeft],
      rolesRotateLeft,
      max: EventStateInfo(state: EventState.start),
    );

    final scenarioHor = custom<double>(
      [signHor],
      roleHor,
      min: 0,
      max: 600,
    );

    final scenarioVer = custom<double>(
      [signVer],
      roleVer,
      min: 0,
      max: 300,
    );

    var one = Combine.and([
      scenarioHor,
      rotate,
      rotateLeft,
    ]);

    return Combine.and([
      one,
      scenarioVer,
    ]);
  }
}
