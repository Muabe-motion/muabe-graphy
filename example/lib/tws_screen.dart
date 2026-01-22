import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class TwsScreen extends StatefulWidget {
  const TwsScreen({super.key});

  @override
  State<TwsScreen> createState() => _TwsScreenState();
}

class _TwsScreenState extends State<TwsScreen> {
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
          playAssets: const ['assets/videos/tws.mp4'],
        ),
      ),
    );
  }
}

class TriggerScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final drag = dragGestureDetector.move.delta().toDouble.getX;
    final play =
        Roles<double>().playVideo(videoController, from: 0, to: 570).toList();

    final dragPlay = custom<double>([drag], play, min: 0, max: -300);

    final release = dragGestureDetector.end.event();
    final playRest = Roles<EventStateInfo>()
        .playVideo(videoController, state: EventState.end, from: 570)
        .toList();

    final releasePlay = custom<EventStateInfo>(
      [release],
      playRest,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    return Combine.next([dragPlay, releasePlay]);
  }
}
