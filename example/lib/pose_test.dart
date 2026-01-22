import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class PoseTest extends StatefulWidget {
  const PoseTest({super.key});

  @override
  State<PoseTest> createState() => _PoseTestState();
}

class _PoseTestState extends State<PoseTest> {
  final scenario = PoseScenario();

  @override
  Widget build(BuildContext context) {
    return Scene(
      actors: [
        Actor.video(
          scenario: scenario,
          playAssets: const ['assets/videos/arm_jump.mp4'],
          width: MediaQuery.of(context).size.width,
          initialPosition: Offset(
            0,
            0,
          ),
        )
      ],
    );
  }
}

class PoseScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final pose = poseDetector.pose.move();
    final play = Roles<double>().playVideo(videoController, to: 3000).toList();
    final a = custom<double>([pose], play, min: 0, max: 10);

    final timing = videoPlayerDetector.timing(timing: 3000);
    final play2 = Roles<EventStateInfo>()
        .playSound(
            asset: 'assets/sound/chapa.mp3', state: EventState.end, id: 'chapa')
        .toList();
    final b = custom<EventStateInfo>(
      [timing],
      play2,
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.next([a, b]);
  }
}
