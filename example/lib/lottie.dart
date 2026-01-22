import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class WalkingRobotLottie extends StatefulWidget {
  const WalkingRobotLottie({super.key});

  @override
  State<WalkingRobotLottie> createState() => WalkingRobotLottieState();
}

class WalkingRobotLottieState extends State<WalkingRobotLottie>
    with SingleTickerProviderStateMixin {
  final scenario = LottieScenario();
  late AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(vsync: this);
  }

  var slider = 0.0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.lottie(
              scenario: scenario,
              asset: 'assets/lotties/walking_robot.json',
              height: 200,
            )
          ],
        ),
      ),
    );
  }
}

class LottieScenario extends LottieScenarioController {
  @override
  Scenario create() {
    final dragSign = dragGestureDetector.move.delta().toDouble.getX;
    final moveRole = Roles<double>().moveHorizontal().toList();

    final move = custom<double>(
      [dragSign],
      moveRole,
      min: 0,
      max: 400,
    );

    final dragRight = dragGestureDetector.move
        .delta(id: 'rotateRight')
        .toEventStateInfo
        .right;
    final rotateRole = Roles<EventStateInfo>().rotateHorizontal(
      start: 0,
      end: 180,
      state: EventState.start,
    );

    final rotate = custom<EventStateInfo>([dragRight], rotateRole.toList(),
        max: EventStateInfo(state: EventState.start));

    final dragLeft =
        dragGestureDetector.move.delta(id: 'rotateLeft').toEventStateInfo.left;
    final rotateLeftRole = Roles<EventStateInfo>().rotateHorizontal(
      start: 180,
      end: 0,
      state: EventState.start,
    );

    final rotateLeft = custom<EventStateInfo>(
      [dragLeft],
      rotateLeftRole.toList(),
      max: EventStateInfo(
        state: EventState.start,
      ),
    );

    final left = dragGestureDetector.move
        .delta(
          id: 'left',
        )
        .toDouble
        .left;
    final lottieLeft = Roles<double>()
        .playLottie(
          lottieController,
          loopSize: 200,
        )
        .toList();
    final leftLottiePlay = custom<double>(
      [left],
      lottieLeft,
      min: 0,
      max: 400,
    );

    final right = dragGestureDetector.move.delta(id: 'right').toDouble.right;
    final lottieRight = Roles<double>()
        .playLottie(
          lottieController,
          loopSize: 200,
        )
        .toList();
    final rightLottiePlay = custom<double>(
      [right],
      lottieRight,
      min: 0,
      max: 400,
    );

    return Combine.and([
      move,
      rotate,
      rotateLeft,
      leftLottiePlay,
      rightLottiePlay,
    ]);
  }
}
