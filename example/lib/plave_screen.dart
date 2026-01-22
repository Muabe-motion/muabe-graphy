import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class PlaveScreen extends StatefulWidget {
  const PlaveScreen({super.key});

  @override
  State<PlaveScreen> createState() => _PlaveScreenState();
}

class _PlaveScreenState extends State<PlaveScreen> {
  final scenario = TriggerScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              scenario: scenario,
              width: 220,
              height: 220,
              initialPosition: const Offset(0, 0),
              isExpand: true,
              // sectionColor: Colors.amber.withOpacity(0.5),
            ),
          ],
          playAssets: const ['assets/videos/plave.mp4'],
        ),
      ),
    );
  }
}

class TriggerScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final drag = dragGestureDetector.pinch.scale().value;
    final play =
        Roles<double>().playVideo(videoController, from: 0, to: 1220).toList();

    final dragPlay = custom<double>([drag], play, min: 0, max: -1.2);

    final release = dragGestureDetector.end.event();
    final playRest = Roles<EventStateInfo>()
        .playVideo(videoController, state: EventState.end, from: 1220, to: 2850)
        .toList();

    final releasePlay = custom<EventStateInfo>([release], playRest,
        max: EventStateInfo(
          state: EventState.end,
        ));

    return Combine.next([dragPlay, releasePlay]);
  }
}
