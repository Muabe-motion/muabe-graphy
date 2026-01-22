import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class DinoScreen extends StatefulWidget {
  const DinoScreen({super.key});

  @override
  State<DinoScreen> createState() => _DinoScreenState();
}

class _DinoScreenState extends State<DinoScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Scene(
        originSize: const Size(1225, 725),
        actors: [
          Actor(
            width: 567,
            height: 390,
            initialPosition: const Offset(0, 350),
            scenario: EmptyScenario(),
            child: Image.asset('/dino/left-bottom.png'),
          ),
          Actor(
            width: 466,
            height: 237,
            scenario: EmptyScenario(),
            initialPosition: const Offset(0, 124),
            child: Image.asset('/dino/left-one.png'),
          ),
          Actor(
            height: 300,
            scenario: EmptyScenario(),
            initialPosition: const Offset(630, 200),
            child: Container(
              width: 1,
              decoration: BoxDecoration(
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(125),
                    blurRadius: 5,
                    offset: const Offset(-3, 0),
                  ),
                ],
                border: BoxBorder.fromBorderSide(
                  BorderSide(width: 1, color: Colors.grey.withAlpha(50)),
                ),
              ),
            ),
          ),
          Actor(
            name: 'feed',
            scenario: FeedScenario(),
            height: 50,
            width: 110,
            initialPosition: const Offset(520, 220),
            child: Container(
              decoration: BoxDecoration(
                border: const Border(
                  left: BorderSide(color: Colors.grey, width: 1),
                  top: BorderSide(color: Colors.grey, width: 1),
                  bottom: BorderSide(color: Colors.grey, width: 1),
                ),
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  bottomLeft: Radius.circular(20),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 5,
                    offset: const Offset(-2, 0),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Image.asset('/dino/food.png', width: 30),
                  const Text('Feed them!'),
                ],
              ),
            ),
          ),
          Actor.video(
            name: 'first',
            scenario: DragScenario(),
            width: 480,
            height: 431,
            initialPosition: const Offset(810, -60),
            playAssets: const ['/dino/first_key.mp4'],
          ),
          Actor.video(
            name: 'second',
            scenario: DragScenario3(),
            width: 496,
            height: 328,
            initialPosition: const Offset(780, 425),
            playAssets: const ['/dino/second_key.mp4'],
          ),
          Actor.video(
            name: 'third',
            scenario: DragScenario2(),
            width: 338,
            height: 213,
            initialPosition: const Offset(632, 281),
            playAssets: const ['/dino/third_key.mp4'],
          ),
          Actor(
            initialPosition: const Offset(686, 62),
            scenario: EmptyScenario(),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 16),
                children: [
                  TextSpan(
                    text: 'Plateosaurus',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(
                    text: r''' had teeth with small
saw blades to eat plants
as tough as horsetail.''',
                  ),
                ],
              ),
            ),
          ),
          Actor(
            initialPosition: const Offset(930, 353),
            scenario: EmptyScenario(),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 16),
                children: [
                  TextSpan(
                    text: 'Othnielia',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(
                    text: r''' used grooved molars to chew
and eat the soft leaves of plants.''',
                  ),
                ],
              ),
            ),
          ),
          Actor(
            initialPosition: const Offset(720, 590),
            scenario: EmptyScenario(),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 16),
                children: [
                  TextSpan(
                    text: 'Iguanodon',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(
                    text: r''' used its hard beak
and bumpy molars to chew
any type of plant into fine
pieces for a meal.''',
                  ),
                ],
              ),
            ),
          ),
          Actor(
            initialPosition: const Offset(352, 206),
            scenario: EmptyScenario(),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 16),
                children: [
                  TextSpan(
                    text: 'Protoceratops',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(
                    text: r''' had a parrot⁻like
sharp beak to cut and eat grass
and tree leaves from low trees.''',
                  ),
                ],
              ),
            ),
          ),
          Actor(
            initialPosition: const Offset(58, 398),
            scenario: EmptyScenario(),
            child: RichText(
              text: const TextSpan(
                style: TextStyle(fontSize: 16),
                children: [
                  TextSpan(text: 'The long⁻necked'),
                  TextSpan(
                    text: 'Diplodocus',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                  TextSpan(
                    text: r''' ate tree leaves
from high trees. It used its comb⁻like teeth
to rake in and swallow leaves.''',
                  ),
                ],
              ),
            ),
          ),
          Actor(
            initialPosition: const Offset(43, 50),
            scenario: EmptyScenario(),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('/dino/tree.png', width: 60),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    children: [
                      TextSpan(
                        text: r'''Some Dinosaurs Ate Grass and
Tree Leaves''',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyScenario extends ScenarioController {
  @override
  Scenario create() {
    return Combine.and([]);
  }
}

class FeedScenario extends ScenarioController {
  @override
  Scenario create() {
    final drag = dragGestureDetector.move.delta(id: 'DragDelta').toDouble.getY;
    final move = Roles<double>().moveVertical().toList();
    final dragPlay = custom<double>([drag], move, min: 0, max: 200);

    final dragUp = dragGestureDetector.end.event(id: 'DragEnd');
    final dragUpPlay = custom<EventStateInfo>(
      [dragUp],
      [],
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.next([dragPlay, dragUpPlay]);
  }
}

class DragScenario extends VideoScenarioController {
  @override
  Scenario create() {
    return Combine.next([]);
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'feed',
      actionID: 'DragDelta',
      roles: Roles<double>()
          .playVideo(videoController, from: 0, to: 2200)
          .toList(),
      self: this,
    );

    connectionBuilder(
      targetName: 'feed',
      actionID: 'DragEnd',
      roles: Roles<EventStateInfo>()
          .playVideo(videoController, state: EventState.end)
          .toList(),
      self: this,
    );
  }
}

class DragScenario2 extends VideoScenarioController {
  @override
  Scenario create() {
    return Combine.next([]);
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'feed',
      actionID: 'DragDelta',
      roles: Roles<double>()
          .playVideo(videoController, from: 0, to: 1280)
          .toList(),
      self: this,
    );

    connectionBuilder(
      targetName: 'feed',
      actionID: 'DragEnd',
      roles: Roles<EventStateInfo>()
          .playVideo(videoController, state: EventState.end)
          .toList(),
      self: this,
    );
  }
}

class DragScenario3 extends VideoScenarioController {
  @override
  Scenario create() {
    return Combine.next([]);
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'feed',
      actionID: 'DragDelta',
      roles: Roles<double>()
          .playVideo(videoController, from: 0, to: 1500)
          .toList(),
      self: this,
    );

    connectionBuilder(
      targetName: 'feed',
      actionID: 'DragEnd',
      roles: Roles<EventStateInfo>()
          .playVideo(videoController, state: EventState.end)
          .toList(),
      self: this,
    );
  }
}
