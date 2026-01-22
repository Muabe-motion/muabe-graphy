import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class RunningLion extends StatefulWidget {
  const RunningLion({super.key});

  @override
  State<RunningLion> createState() => _RunningLionState();
}

class _RunningLionState extends State<RunningLion> {
  final scenario = RunningScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor(
              scenario: scenario,
              zAxisCorrection: -0.2,
              child: Image.asset('assets/images/lion.png'),
            )
          ],
        ),
      ),
    );
  }
}

class RunningScenario extends ScenarioController {
  @override
  Scenario create() {
    var signHor = dragGestureDetector.move.delta().toDouble.getX;
    var roleHor = Roles<double>().moveHorizontal().toList();
    var scenarioHor = custom<double>([signHor], roleHor, min: 0, max: 300);

    var signVer = dragGestureDetector.move.delta().toDouble.getY;
    var roleVer = Roles<double>().moveVertical().toList();
    var scenarioVer = custom<double>([signVer], roleVer, min: 0, max: 300);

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

    var touchStart = dragGestureDetector.start.event();
    var touchEnd = dragGestureDetector.end.event();
    var roleWaddle = Roles<EventStateInfo>().waddle(
      routine: [-10, -20, 30, 10],
      start: 0,
      on: EventState.start,
      off: EventState.end,
      duration: const Duration(milliseconds: 700),
    ).toList();

    var scenarioWaddle = custom<EventStateInfo>(
      [touchStart, touchEnd],
      roleWaddle,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    return Combine.and(
        [scenarioHor, scenarioVer, rotate, rotateLeft, scenarioWaddle]);
  }
}
