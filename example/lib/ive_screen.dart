import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class IveScreen extends StatefulWidget {
  const IveScreen({super.key});

  @override
  State<IveScreen> createState() => _IveScreenState();
}

class _IveScreenState extends State<IveScreen> {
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
          playAssets: const ['assets/videos/ive.mp4'],
          onDoneScenario: (name, controller, [isPlayerDone]) {
            print(
                'actor name : $name, controller : ${controller.toString()}, isPlayerDone : $isPlayerDone');
          },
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
        Roles<double>().playVideo(videoController, from: 0, to: 300).toList();

    final dragPlay = custom<double>([drag], play, min: 0, max: 300);

    final detector = scenarioDoneDetector.event(scenario: dragPlay);
    final playRest = Roles<EventStateInfo>()
        .playVideo(videoController, state: EventState.end, from: 300)
        .toList();

    final releasePlay = custom<EventStateInfo>(
      [detector],
      playRest,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    return Combine.next([
      dragPlay,
      releasePlay,
    ]);
  }
}
