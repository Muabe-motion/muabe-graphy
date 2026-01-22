import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class WinterJelly extends StatefulWidget {
  const WinterJelly({super.key});

  @override
  State<WinterJelly> createState() => _WinterJellyState();
}

class _WinterJellyState extends State<WinterJelly> {
  final pullScenario = PullScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              width: 260,
              height: 260,
              initialPosition: const Offset(773, 1354),
              scenario: pullScenario,
              // sectionColor: Colors.amber.withOpacity(0.5),
            ),
          ],
          playAssets: const ['assets/videos/winter_full.mp4'],
          // autoPlay: true,
          // loop: true,
          // autoPlayFrom: 0,
          // autoPlayTo: 0.323,
        ),
      ),
    );
  }
}

class PullScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final pull = dragGestureDetector.move.delta().toDouble.getX;
    final play = Roles<double>()
        .playVideo(
          videoController,
          from: 4860,
          to: 6880,
        )
        .toList();

    final pullPlay = custom<double>(
      [pull],
      play,
      max: -300,
      min: 0,
    );

    final release = dragGestureDetector.end.event();
    final releasePlay = custom<EventStateInfo>(
      [release],
      Roles<EventStateInfo>()
          .playVideoBack(
            videoController,
            state: EventState.end,
            offset: 4930,
          )
          .toList(),
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    final dragEnd = dragGestureDetector.end.event();
    final playRemain = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          from: 6880,
          to: 11000,
          state: EventState.end,
        )
        .toList();

    final endPlay = custom<EventStateInfo>(
      [dragEnd],
      playRemain,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    return Combine.next([
      Combine.and([
        pullPlay,
        releasePlay,
      ]),
      endPlay
    ]);
  }
}
