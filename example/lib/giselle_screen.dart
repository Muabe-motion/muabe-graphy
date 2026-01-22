import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class GiselleScreen extends StatefulWidget {
  const GiselleScreen({super.key});

  @override
  State<GiselleScreen> createState() => _GiselleScreenState();
}

class _GiselleScreenState extends State<GiselleScreen> {
  final pullScenario = PullScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              width: 220,
              height: 220,
              initialPosition: const Offset(518, 704),
              scenario: pullScenario,
              // sectionColor: Colors.amber.withOpacity(0.5),
            ),
          ],
          playAssets: const ['assets/videos/giselle_full.mp4'],
          // autoPlay: true,
          // loop: true,
          // autoPlayFrom: 0,
          // autoPlayTo: 0.66,
        ),
      ),
    );
  }
}

class PullScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final auto = actorBuildDetector.event();
    final autoPlay = Roles<EventStateInfo>().playVideo(
      videoController,
      from: 0,
      to: 4860,
      state: EventState.start,
      loop: true,
    );
    final autoSign = custom<EventStateInfo>(
      [auto],
      autoPlay.toList(),
      max: EventStateInfo(
        state: EventState.start,
      ),
    );

    final pull = dragGestureDetector.move.delta().toDouble.getX;
    final play = Roles<double>()
        .playVideo(
          videoController,
          from: 4860,
          to: 5820,
        )
        .toList();

    final pullPlay = custom<double>(
      [pull],
      play,
      max: 140,
      min: 0,
    );

    final dragEnd = dragGestureDetector.end.event();
    final playRemain = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          from: 5820,
          to: 6770,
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
      autoSign,
      pullPlay,
      endPlay,
    ]);
  }
}
