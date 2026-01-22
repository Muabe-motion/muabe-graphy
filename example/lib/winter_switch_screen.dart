import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class WinterSwitchScreen extends StatefulWidget {
  const WinterSwitchScreen({super.key});

  @override
  State<WinterSwitchScreen> createState() => _WinterSwitchScreenState();
}

class _WinterSwitchScreenState extends State<WinterSwitchScreen> {
  final scenarioA = TestScenarioA();
  final scenarioB = TestScenarioB();
  final scenarioC = TestScenarioC();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.video(
              name: 'AAA',
              scenario: scenarioA,
              playAssets: const [
                'assets/videos/1744376725876216_145_206.mp4_part_A.mp4'
              ],
              width: MediaQuery.of(context).size.width,
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            ),
            Actor.video(
              name: "BBB",
              scenario: scenarioB,
              playAssets: const [
                'assets/videos/1744376725876216_145_206.mp4_part_B.mp4'
              ],
              width: MediaQuery.of(context).size.width,
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            ),
            Actor.video(
              name: "CCC",
              scenario: scenarioC,
              playAssets: const [
                'assets/videos/1744376725876216_145_206.mp4_part_C.mp4'
              ],
              width: MediaQuery.of(context).size.width,
              allowInitialVisibility: false,
            ),
          ],
          isSequencedScene: true,
          onDoneScenario: (name, controller, [isPlayerDone]) async {
            // var currentPosition =
            //     await controller.sceneModel.videoPlayerController?.position;

            // if (currentPosition!.inMilliseconds ==
            //     int.parse(widget.feedInfo['duration'])) {
            //   Timer(Duration(milliseconds: 500), () {
            //     setState(() {
            //       context.read<FeedModel>().setIsScrollable(true);
            //       isSealed = !isSealed;
            //       setScenario();
            //     });
            //   });
            //   return;
            // }
          },
        ),
      ),
    );
  }
}

class TestScenarioA extends VideoScenarioController {
  @override
  Scenario create() {
    final auto = actorBuildDetector.event();
    final play = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          state: EventState.start,
        )
        .toList();

    final videoDetector = videoPlayerDetector.event();

    final autoPlay = custom<EventStateInfo>(
      [auto, videoDetector],
      play,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    return autoPlay;
  }
}

class TestScenarioB extends VideoScenarioController {
  @override
  Scenario create() {
    final drag = dragGestureDetector.move.delta().toDouble.getX;
    final play = Roles<double>().playVideo(videoController, from: 0, to: 2030);

    final dragScenario =
        custom<double>([drag], play.toList(), min: 0, max: 300);
    // final dragEnd = dragGestureDetector.end.event();
    // final endScenario = custom<EventState>([dragEnd], [], max: EventState.end);

    return Combine.next([dragScenario]);
  }
}

class TestScenarioC extends VideoScenarioController {
  @override
  Scenario create() {
    final auto = actorBuildDetector.event();
    final play = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          state: EventState.start,
        )
        .toList();

    // final videoDetector = videoPlayerDetector.event();

    final autoPlay = custom<EventStateInfo>(
      [
        auto,
      ],
      play,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );

    return autoPlay;
  }
}
