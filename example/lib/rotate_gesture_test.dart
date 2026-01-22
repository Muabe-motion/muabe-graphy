import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class RotateGestureTest extends StatefulWidget {
  const RotateGestureTest({super.key});

  @override
  State<RotateGestureTest> createState() => _RotateGestureTestState();
}

class _RotateGestureTestState extends State<RotateGestureTest>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rotateScenario = TestScenario();
    final rotateScenario2 = TestScenario2();

    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.video(
              scenario: rotateScenario,
              playAssets: const ['assets/videos/display-rotate.mp4'],
              width: MediaQuery.of(context).size.width,
              initialPosition: const Offset(
                0,
                0,
              ),
            ),
            Actor.video(
              scenario: rotateScenario2,
              playAssets: const ['assets/videos/display-rotate.mp4'],
              width: MediaQuery.of(context).size.width,
              initialPosition: const Offset(
                0,
                380,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class TestScenario extends VideoScenarioController {
  @override
  Scenario create() {
    var pinch = dragGestureDetector.move
        .rotate(
          reverse: true,
        )
        .value;

    var dicompose = Roles<double>()
        .playVideo(
          videoController,
          from: 0.42,
          to: 1,
        )
        .toList();

    final two = custom<double>(
      [pinch],
      dicompose,
      min: 0,
      max: 360,
    );

    return Combine.next([
      two,
    ]);
  }
}

class TestScenario2 extends VideoScenarioController {
  @override
  Scenario create() {
    var pinch = dragGestureDetector.pinch
        .rotate(
          reverse: true,
        )
        .value;

    var dicompose = Roles<double>()
        .playVideo(
          videoController,
          from: 0.42,
          to: 1,
        )
        .toList();

    final two = custom<double>(
      [pinch],
      dicompose,
      min: 0,
      max: 180,
    );

    return Combine.next([
      two,
    ]);
  }
}
