import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class Monalisa extends StatefulWidget {
  const Monalisa({super.key});

  @override
  State<Monalisa> createState() => _MonalisaState();
}

class _MonalisaState extends State<Monalisa> {
  final scenario = TestScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              name: 'first',
              scenario: scenario,
              initialPosition: Offset.zero,
              width: 1280,
              height: 780,
              sectionColor: Colors.red.withAlpha(150),
              allowContinueVisibility: false,
              allowInitialVisibility: false,
            ),
            MultiActor(
              actors: [
                Actor(
                  name: 'multi-first',
                  scenario: DragScenario(),
                  isInMultiActor: true,
                  child: Container(
                    height: 200,
                    width: 200,
                    color: Colors.blue,
                  ),
                ),
                Actor(
                  name: 'multi-second',
                  scenario: DragVerticalScenario(),
                  isInMultiActor: true,
                  initialPosition: const Offset(300, 300),
                  child: Container(
                    height: 200,
                    width: 200,
                    color: Colors.green,
                  ),
                ),
                Actor(
                  name: 'multi-third',
                  scenario: Rotate(),
                  isInMultiActor: true,
                  initialPosition: const Offset(500, 500),
                  child: Container(
                    height: 200,
                    width: 200,
                    color: Colors.amber,
                  ),
                )
              ],
              allowContinueVisibility: false,
              allowInitialVisibility: false,
              doneOption: And.ONE_DONE,
            ),
            Actor.videoContol(
              name: 'second',
              scenario: EmptyScenario(),
              width: 1280,
              height: 780,
              initialPosition: Offset.zero,
              sectionColor: Colors.purple.withAlpha(150),
              allowContinueActing: false,
              allowContinueVisibility: false,
              allowInitialActing: false,
              allowInitialVisibility: false,
            ),
          ],
          playAssets: const [
            'assets/videos/poop_explorers_fixed.mp4',
            'assets/videos/poop_explorers_fixed.mp4',
            'assets/videos/airpod.mp4'
          ],
          isSequencedScene: true,
        ),
      ),
    );
  }
}

class TestScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final drag = tapGestureDetector.tapUp.event();
    final play1 = Roles<EventStateInfo>()
        .playVideo(videoController, state: EventState.end, id: 'poop')
        .toList();
    final one = custom<EventStateInfo>(
      [drag],
      play1,
      max: EventStateInfo(state: EventState.end),
    );

    final tap = videoPlayerDetector.timing(id: 'poop', timing: 6000);
    final change = Roles<EventStateInfo>()
        .changeVideoIndex(
          videoController,
          index: 2,
          state: EventState.end,
          id: 'airpod',
          autoStart: true,
        )
        .toList();

    final two = custom<EventStateInfo>(
      [tap],
      change,
      max: EventStateInfo(state: EventState.end),
    );

    final timing = tapGestureDetector.tapUp.event();
    final sound = Roles<EventStateInfo>()
        .changeVideoIndex(
          videoController,
          index: 1,
          state: EventState.end,
          from: 0,
          id: 'poop2',
          autoStart: true,
        )
        .toList();

    final three = custom<EventStateInfo>(
      [timing],
      sound,
      max: EventStateInfo(state: EventState.end),
    );

    final timing2 = videoPlayerDetector.timing(id: 'poop2', timing: 5000);
    final sound2 = Roles<EventStateInfo>()
        .changeVideoIndex(
          videoController,
          index: 2,
          state: EventState.end,
          from: 0,
          id: 'airpod2',
          autoStart: true,
        )
        .toList();

    final four = custom<EventStateInfo>(
      [timing2],
      sound2,
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.next([
      one,
      two,
      three,
      four,
    ]);

    // final video2 = videoPlayerDetector.timing(
    //   timing: 10000,
    // );
    // final stop = Roles<EventStateInfo>()
    //     .stopSound(
    //       id: 'chapa',
    //       state: EventState.end,
    //     )
    //     .toList();

    // final three = custom<EventStateInfo>(
    //   [video2],
    //   stop,
    //   max: EventStateInfo(state: EventState.end),
    // );

    // return Combine.next([
    //   one,
    //   two,
    //   three,
    // ]);

    // final video3 = videoPlayerDetector.timing(
    //   timing: 13000,
    // );
    // final up = Roles<EventStateInfo>()
    //     .stopSound(
    //       id: 'chapa',
    //       state: EventState.end,
    //     )
    //     .toList();

    // final four = custom<EventStateInfo>(
    //   [video3],
    //   up,
    //   max: EventStateInfo(state: EventState.end),
    // );

    // final video4 = videoPlayerDetector.timing(
    //   timing: 14000,
    // );
    // final resume = Roles<EventStateInfo>()
    //     .playSound(
    //       id: 'chapa',
    //       asset: 'assets/sound/chapa.mp3',
    //       state: EventState.end,
    //       fadeInDuration: const Duration(milliseconds: 500),
    //     )
    //     .toList();

    // final five = custom<EventStateInfo>(
    //   [video4],
    //   resume,
    //   max: EventStateInfo(state: EventState.end),
    // );

    // final video5 = videoPlayerDetector.timing(
    //   timing: 16000,
    // );
    // final resume2 = Roles<EventStateInfo>()
    //     .playSound(
    //       id: 'game',
    //       asset: 'assets/sound/game.mp3',
    //       state: EventState.end,
    //       fadeInDuration: const Duration(milliseconds: 500),
    //     )
    //     .toList();

    // final six = custom<EventStateInfo>(
    //   [video5],
    //   resume2,
    //   max: EventStateInfo(state: EventState.end),
    // );
    return one;
    return Combine.next([
      // one,
      // two,
      // three,
      // four,
      // five,
      // six,
    ]);
  }
}

class DragScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta(id: '111').toDouble.getX;
    final move = Roles<double>().moveHorizontal().toList();

    return custom<double>([sign], move, min: 0, max: 200);
  }
}

class DragVerticalScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getY;
    final move = Roles<double>().moveVertical().toList();

    return custom<double>([sign], move, min: 0, max: 200);
  }
}

class Rotate extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getX;
    final move = Roles<double>().rotateHorizontal().toList();

    return custom<double>([sign], move, min: 0, max: 2000);
  }
}

class EmptyScenario extends ScenarioController {
  @override
  Scenario create() {
    return Combine.and([]);
  }
}
