import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

/// 충돌 감지용 위젯의 공통 인터페이스

class CollisionActorScreen extends StatefulWidget {
  const CollisionActorScreen({super.key});

  @override
  State<CollisionActorScreen> createState() => CollisionActorScreenState();
}

class CollisionActorScreenState extends State<CollisionActorScreen> {
  final dino = CollisionScenario();
  final test = TestScenario();
  final food = FoodScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child:
            //
            Scene(
          //   VideoScene.asset(
          // playAssets: ['dino/first_key.mp4'],
          // isSequencedScene: true,
          actors: [
            Actor.video(
              name: 'Dino',
              scenario: dino,
              width: 200,
              height: 300,
              playAssets: const ['dino/first_key.mp4'],
              collider: CircleCollider(
                shape: CircleColliderShape(
                  localPosition:
                      const Offset(100, 150), // 중심점 기준 (left-top + radius)
                  radius: 100, // 반지름
                ),
                color: Colors.black,
              ),
            ),
            Actor(
              name: 'Grass',
              width: 500,
              height: 168,
              scenario: test,
              initialPosition: const Offset(0, 400),
              collider: RectangleCollider(
                shape: RectangleColliderShape(
                  localPosition: const Offset(0, 0), // Actor 중심 기준 상대 위치
                  size: const Size(500, 168), // 콜라이더 크기
                ),
                color: Colors.amber,
              ),
              child: Image.asset(
                'dino/tree.png',
                width: 500,
                fit: BoxFit.fitWidth,
              ),
            ),
            // Actor(
            //   name: 'Food',
            //   width: 100,
            //   scenario: food,
            //   initialPosition: const Offset(250, 250),
            //   collider: CircleCollider(
            //     shape: CircleColliderShape(
            //       localPosition: const Offset(50, 50),
            //       radius: 50,
            //     ),
            //   ),
            //   child: Image.asset(
            //     'dino/food.png',
            //     fit: BoxFit.fitWidth,
            //   ),
            // ),
          ],
        ),
      ),
    );
  }
}

class FoodScenario extends ScenarioController {
  @override
  Scenario create() {
    final signHor = dragGestureDetector // Detector
        .move
        .delta() // Action
        .toDouble // Behavior(Module)
        .getX; // Translator

    final signVer = dragGestureDetector // Detector
        .move
        .delta() // Action
        .toDouble // Behavior(Module)
        .getY; // Translator

    final roleHor = Roles<double>().moveHorizontal().toList();
    final roleVer = Roles<double>().moveVertical().toList();

    final scenarioHor = custom<double>(
      [signHor],
      roleHor,
      min: -2000,
      max: 6000,
    );

    final scenarioVer = custom<double>(
      [signVer],
      roleVer,
      min: -2000,
      max: 6000,
    );

    return Combine.and([
      scenarioHor,
      scenarioVer,
    ]);
  }
}

class CollisionScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final collision = collisionDetector.enter(opponents: ['Grass']);
    final play = Roles<EventStateInfo>().playVideo(
      videoController,
      state: EventState.start,
    );

    final enter = custom<EventStateInfo>(
      [collision],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );

    final collisionOut = collisionDetector.exit(opponents: ['Grass']);
    final stop = Roles<EventStateInfo>()
        .stopVideo(videoController, state: EventState.end)
        .toList();

    final out = custom<EventStateInfo>(
      [collisionOut],
      stop,
      max: EventStateInfo(state: EventState.start),
    );

    return Combine.and([enter, out]);
  }
}

class TestScenario extends ScenarioController {
  @override
  Scenario create() {
    final signHor = dragGestureDetector // Detector
        .move
        .delta() // Action
        .toDouble // Behavior(Module)
        .getX; // Translator

    final signVer = dragGestureDetector // Detector
        .move
        .delta() // Action
        .toDouble // Behavior(Module)
        .getY; // Translator

    final roleHor = Roles<double>().moveHorizontal().toList();
    final roleVer = Roles<double>().moveVertical().toList();

    final scenarioHor = custom<double>(
      [signHor],
      roleHor,
      min: -2000,
      max: 6000,
    );

    final scenarioVer = custom<double>(
      [signVer],
      roleVer,
      min: -2000,
      max: 6000,
    );

    final collision = collisionDetector.exit(opponents: ['Dino']);
    custom<EventStateInfo>(
      [collision],
      [],
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.and([
      scenarioHor,
      scenarioVer,
    ]);
  }
}
