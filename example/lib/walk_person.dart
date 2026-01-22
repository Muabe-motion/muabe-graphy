import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class WalkPerson extends StatefulWidget {
  const WalkPerson({super.key});

  @override
  State<WalkPerson> createState() => _WalkPersonState();
}

class _WalkPersonState extends State<WalkPerson> {
  final scenario = WalkingScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor(
              scenario: scenario,
              child: Image.asset('assets/images/boy.png'),
            ),
          ],
        ),
      ),
    );
  }
}

class WalkingScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getX;
    final roles = Roles<double>().moveHorizontal().toList();

    var move = custom<double>(
      [sign],
      roles,
      min: 0,
      max: 300,
    );

    final signRotate =
        dragGestureDetector.move.delta(id: 'right').toEventStateInfo.right;

    final rolesRotate = Roles<EventStateInfo>()
        .rotateHorizontal(start: 180, end: 0, state: EventState.start)
        .toList();

    final rotate = custom<EventStateInfo>(
      [signRotate],
      rolesRotate,
      max: EventStateInfo(state: EventState.start),
    );

    final signRotateLeft =
        dragGestureDetector.move.delta(id: 'left').toEventStateInfo.left;

    final rolesRotateLeft = Roles<EventStateInfo>()
        .rotateHorizontal(start: 0, end: 180, state: EventState.start)
        .toList();

    final rotateLeft = custom<EventStateInfo>(
      [signRotateLeft],
      rolesRotateLeft,
      max: EventStateInfo(state: EventState.start),
    );

    return Combine.and([
      move,
      rotate,
      rotateLeft,
    ]);
  }
}
