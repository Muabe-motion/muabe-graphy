import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class DisplayRotate extends StatefulWidget {
  const DisplayRotate({super.key});

  @override
  State<DisplayRotate> createState() => _DisplayRotateState();
}

class _DisplayRotateState extends State<DisplayRotate> {
  final rotateScenario = RotateScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.video(
              scenario: rotateScenario,
              playAssets: const ['assets/videos/display-rotate.mp4'],
              width: MediaQuery.of(context).size.width,
              initialPosition: Offset(
                0,
                MediaQuery.of(context).size.height / 2 -
                    (MediaQuery.of(context).size.width / (3 / 4)) / 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class RotateScenario extends VideoScenarioController {
  @override
  Scenario create() {
    var dragVer = dragGestureDetector.move.delta(reverse: true).toDouble.getY;
    var verMove = Roles<double>()
        .playVideo(
          videoController,
          from: 0,
          to: 1000,
        )
        .toList();

    final one = custom<double>(
      [dragVer],
      verMove,
      min: 0,
      max: 100,
    );

    var rotate = dragGestureDetector.move.rotate(reverse: true).value;
    var rotateRole = Roles<double>()
        .playVideo(
          videoController,
          from: 1000,
          to: 2090,
        )
        .toList();

    final two = custom<double>(
      [rotate],
      rotateRole,
      min: 0,
      max: 180,
    );

    var tap = tapGestureDetector.tap.toggle();
    var toggleVideo = Roles<EventStateInfo>()
        .seekVideo(
          videoController,
          to: 2500,
          state: EventState.end,
        )
        .toList();

    final three = custom<EventStateInfo>(
      [tap],
      toggleVideo,
      max: EventStateInfo(
        state: EventState.idle,
      ),
    );
    var tap2 = tapGestureDetector.tap.toggle(id: 'two');
    var toggleVideo2 = Roles<EventStateInfo>()
        .seekVideo(
          videoController,
          to: 2090,
          state: EventState.start,
        )
        .toList();

    final four = custom<EventStateInfo>(
      [tap2],
      toggleVideo2,
      max: EventStateInfo(
        state: EventState.idle,
      ),
    );

    return Combine.next([
      one,
      two,
      Combine.and([three, four]),
    ]);
  }
}
