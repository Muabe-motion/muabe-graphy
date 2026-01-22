import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class AirpodScreen extends StatefulWidget {
  const AirpodScreen({super.key});

  @override
  State<AirpodScreen> createState() => _AirpodScreenState();
}

class _AirpodScreenState extends State<AirpodScreen> {
  final scenario = DragScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.video(
              scenario: scenario,
              playAssets: const ['assets/videos/airpod_keyframe.mp4'],
              width: MediaQuery.of(context).size.width,
              initialPosition: Offset(
                0,
                MediaQuery.of(context).size.height / 2 - 260,
              ),
            )
          ],
        ),
      ),
    );
  }
}

class DragScenario extends VideoScenarioController {
  @override
  Scenario create() {
    /// 구간 1
    final verDrag = dragGestureDetector.move.delta().toDouble.getY;
    final verRole = Roles<double>()
        .playVideo(
          videoController,
          from: 0,
          to: 1630,
        )
        .toList();

    final open = custom<double>(
      [verDrag],
      verRole,
      min: 0,
      max: 200,
    );

    /// 구간 2
    final horDrag = dragGestureDetector.move
        .delta(
          reverse: true,
        )
        .toDouble
        .getX;
    final horRole = Roles<double>()
        .playVideo(
          videoController,
          from: 1630,
          to: 3100,
        )
        .toList();

    final rotate = custom<double>(
      [horDrag],
      horRole,
      min: 0,
      max: 270,
    );

    /// 구간 3
    final rotateDiagonal =
        dragGestureDetector.move.delta(reverse: true).toDouble.getY;
    final diagonalRole = Roles<double>()
        .playVideo(
          videoController,
          from: 3100,
          to: 4400,
        )
        .toList();

    final diagonal = custom<double>(
      [rotateDiagonal],
      diagonalRole,
      min: 0,
      max: 270,
    );

    /// 구간 4
    final verDrag2 = dragGestureDetector.move.delta().toDouble.getY;
    final verRole2 = Roles<double>()
        .playVideo(
          videoController,
          from: 4400,
          to: 5590,
        )
        .toList();

    final rotateVer = custom<double>(
      [verDrag2],
      verRole2,
      min: 0,
      max: 200,
    );

    return Combine.next([
      open,
      rotate,
      diagonal,
      rotateVer,
    ]);
  }
}
