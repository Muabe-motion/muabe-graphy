import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class EditorTestScreen extends StatefulWidget {
  const EditorTestScreen({super.key});

  @override
  State<EditorTestScreen> createState() => _EditorTestScreenState();
}

class _EditorTestScreenState extends State<EditorTestScreen> {
  final first = First();
  final second = Second();
  final third = Third();

  @override
  Widget build(BuildContext context) {
    return VideoScene.network(
      actors: [
        Actor.videoContol(
          name: 'ALONE',
          scenario: third,
          width: 1280,
          height: 720,
          initialPosition: Offset.zero,
          allowInitialVisibility: false,
          allowContinueVisibility: false,
          sectionColor: Colors.red,
        ),
        MultiActor(
          actors: [
            Actor.videoContol(
              name: 'MULTI',
              scenario: first,
              width: 177,
              height: 61,
              initialPosition: const Offset(1067, 625),
              isInMultiActor: true,
              sectionColor: Colors.blue,
            ),
            // Actor.videoContol(
            //   scenario: second,
            //   width: 200,
            //   height: 200,
            //   initialPosition: const Offset(250, 0),
            //   isInMultiActor: true,
            // )
          ],
          allowInitialVisibility: false,
          allowContinueVisibility: false,
          doneOption: 'One',
        ),
        // Actor.videoContol(
        //   name: 'ALONE',
        //   scenario: third,
        //   width: 1280,
        //   height: 720,
        //   initialPosition: Offset.zero,
        //   allowInitialVisibility: false,
        //   allowContinueVisibility: false,
        //   sectionColor: Colors.red,
        // ),
      ],
      playAssets: const [
        'https://muabe-lab-proxy.dev-ef9.workers.dev/video/interactive_book/davinci_final_v1.mp4'
      ],
      isSequencedScene: true,
    );
  }
}

class First extends VideoScenarioController {
  @override
  Scenario create() {
    final sign = tapGestureDetector.tapUp.event();
    final play = Roles<EventStateInfo>().playVideo(
      videoController,
      state: EventState.end,
      from: 20000,
      to: 25000,
    );

    return custom<EventStateInfo>(
      [sign],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );
  }
}

class Second extends VideoScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getY;
    final play =
        Roles<double>().playVideo(videoController, from: 6000, to: 9000);

    return custom<double>(
      [sign],
      play.toList(),
      min: 0,
      max: 500,
    );
  }
}

class Third extends VideoScenarioController {
  @override
  Scenario create() {
    final sign = tapGestureDetector.tapUp.event();
    final play = Roles<EventStateInfo>().playVideo(
      videoController,
      from: 0,
      to: 5000,
      state: EventState.end,
    );

    return custom<EventStateInfo>(
      [sign],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );
  }
}
