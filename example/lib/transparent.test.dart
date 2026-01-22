import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class TransparentTestScreen extends StatefulWidget {
  const TransparentTestScreen({super.key});

  @override
  State<TransparentTestScreen> createState() => _TransparentTestScreenState();
}

class _TransparentTestScreenState extends State<TransparentTestScreen> {
  final background = EmptyScenario();
  final character = CharacterScenario();
  final vapor = VaporScenario();
  final coffe = CoffeScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              scenario: background,
              initialPosition: const Offset(0, 0),
            ),
            Actor.layer(
              scenario: character,
              asset: 'assets/videos/test/character.mp4',
              height: 1168,
              width: 784,
              initialPosition: Offset(0, 0),
              sectionColor: Colors.red,
              // width: MediaQuery.of(context).size.width,
            ),
            Actor.layer(
              scenario: coffe,
              asset: 'assets/videos/test/coffe.mp4',
              height: 300,
              width: 350,
              initialPosition: Offset(300, 920),
              // width: MediaQuery.of(context).size.width,
            ),
            Actor.layer(
              scenario: vapor,
              asset: 'assets/videos/test/vapor.mp4',
              width: 300,
              height: 400,
              initialPosition: Offset(350, 400),
              // width: MediaQuery.of(context).size.width,
            ),
          ],
          playAssets: const [
            'assets/videos/test/back_winter.mp4',
          ],
          combiner: Combine.and,
        ),
      ),
    );
  }
}

class EmptyScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final sign = actorBuildDetector.event(id: 'Background');
    final play = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          state: EventState.start,
          loop: true,
        )
        .toList();

    return custom<EventStateInfo>(
      [sign],
      play,
      max: EventStateInfo(state: EventState.end),
    );
  }
}

class CharacterScenario extends TransparentVideoScenarioController {
  @override
  Scenario create() {
    final actor = actorBuildDetector.event();
    final play = Roles<EventStateInfo>().playTransparentVideo(
      controller,
      state: EventState.start,
      loop: true,
    );

    return custom<EventStateInfo>(
      [actor],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );
  }
}

class VaporScenario extends TransparentVideoScenarioController {
  @override
  Scenario create() {
    final actor = actorBuildDetector.event();
    final play = Roles<EventStateInfo>().playTransparentVideo(
      controller,
      state: EventState.start,
      loop: true,
    );

    return custom<EventStateInfo>(
      [actor],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );
  }
}

class CoffeScenario extends TransparentVideoScenarioController {
  @override
  Scenario create() {
    final actor = actorBuildDetector.event();
    final play = Roles<EventStateInfo>().playTransparentVideo(
      controller,
      state: EventState.start,
      loop: true,
    );

    final autoPlay = custom<EventStateInfo>(
      [actor],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );

    final dragX = dragGestureDetector.move.delta().toDouble.getX;
    final dragY = dragGestureDetector.move.delta().toDouble.getY;
    final playX = Roles<double>().moveHorizontal();
    final playY = Roles<double>().moveVertical();

    final dragMoveX = custom<double>(
      [dragX],
      playX.toList(),
      max: 250,
      min: -200,
    );
    final dragMoveY = custom<double>(
      [dragY],
      playY.toList(),
      max: 30,
      min: 0,
    );

    return Combine.and([autoPlay, dragMoveX, dragMoveY]);
  }
}
