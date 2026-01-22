import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class PoopTest extends StatefulWidget {
  const PoopTest({super.key});

  @override
  State<PoopTest> createState() => _PoopTestState();
}

class _PoopTestState extends State<PoopTest> {
  final scenario = DragScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: VideoScene.asset(
          playAssets: const ['assets/videos/poop_explorers.mp4'],
          actors: [
            Actor.videoContol(
              scenario: scenario,
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height,
              initialPosition: Offset(
                0,
                MediaQuery.of(context).size.height / 2 - 260,
              ),
              sectionColor: Colors.red.withAlpha(200),
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            )
          ],
          isSequencedScene: true,
        ),
      ),
    );
  }
}

class DragScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final actor = actorBuildDetector.event();
    final acrole = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          state: EventState.start,
          from: 0,
          to: 30429.345,
          loop: true,
        )
        .toList();

    final acsi = custom<EventStateInfo>(
      [actor],
      acrole,
      max: EventStateInfo(state: EventState.start),
    );

    final tap = tapGestureDetector.tap.count(number: 2, max: 2);
    final tapR = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          from: 40000.026,
          to: 48353.48,
          state: EventState.progress,
        )
        .toList();

    final tasi = custom<EventStateInfo>(
      [tap],
      tapR,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    return Combine.next(
      [
        acsi,
        tasi,
      ],
    );
  }
}
