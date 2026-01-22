import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class MultiActorTestScreen extends StatefulWidget {
  const MultiActorTestScreen({super.key});

  @override
  State<MultiActorTestScreen> createState() => _MultiActorTestScreenState();
}

class _MultiActorTestScreenState extends State<MultiActorTestScreen> {
  final first = FirstScenario();
  final second = SecondScenario();
  final third = ThirdScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: VideoScene.asset(
        actors: [
          // Actor.videoContol(
          //   scenario: first,
          //   width: 100,
          //   height: 100,
          //   initialPosition: const Offset(0, 0),
          //   sectionColor: Colors.green.withAlpha(100),
          //   // isInMultiActor: true,
          //   allowInitialVisibility: false,
          //   allowContinueVisibility: false,
          // ),
          MultiActor(
            actors: [
              Actor.videoContol(
                name: 'First',
                scenario: first,
                width: 100,
                height: 100,
                initialPosition: const Offset(0, 0),
                sectionColor: Colors.green.withAlpha(100),
                isInMultiActor: true,
              ),
              Actor.videoContol(
                name: 'Second',
                scenario: second,
                width: 1215,
                height: 730,
                initialPosition: const Offset(350, 220),
                sectionColor: Colors.blue.withAlpha(100),
                isInMultiActor: true,
              ),
            ],
            doneOption: And.ALL_DONE,
            allowContinueActing: false,
            allowContinueVisibility: false,
          ),
          Actor.videoContol(
            name: 'Third',
            scenario: ThirdScenario(),
            width: 100,
            height: 100,
            initialPosition: const Offset(0, 0),
            sectionColor: Colors.red.withAlpha(100),
            allowInitialVisibility: false,
            allowContinueVisibility: false,
          )
        ],
        combiner: Combine.next,
        playAssets: const ['videos/poop_explorers.mp4'],
        isSequencedScene: true,
      ),
    );
  }
}

class FirstScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final sign = actorBuildDetector.event(id: 'new_page30-s2-ac1');
    final roles = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          id: 'first',
          state: EventState.start,
          to: 3000,
        )
        .toList();

    var ac = custom<EventStateInfo>(
      [sign],
      roles,
      max: EventStateInfo(state: EventState.start),
    );

    final sign2 = videoPlayerDetector.timing(
      id: 'first',
      timing: 3000,
    );
    final roles2 = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          id: 'first',
          state: EventState.end,
          from: 40000,
          to: 45000,
          loop: true,
        )
        .toList();

    var timing1 = custom<EventStateInfo>(
      [sign2],
      roles2,
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.next([ac, timing1]);
  }
}

class SecondScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final sign3 = dragGestureDetector.end.event(id: 'new_page30-s3-dragEnd');
    var dragEnd = custom<EventStateInfo>(
      [sign3],
      [],
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.and([
      dragEnd,
    ], priorityOption: Combine.priorityBest);
  }
}

class ThirdScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final sign = tapGestureDetector.tapUp.event(id: 'new-page30-s4-ac');
    final roles = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          id: 'third',
          state: EventState.end,
          from: 135000,
        )
        .toList();

    var ac = custom<EventStateInfo>(
      [sign],
      roles,
      max: EventStateInfo(state: EventState.end),
    );

    return ac;
  }
}
