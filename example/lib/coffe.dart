import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class CoffeScreen extends StatefulWidget {
  const CoffeScreen({super.key});

  @override
  State<CoffeScreen> createState() => _CoffeScreenState();
}

class _CoffeScreenState extends State<CoffeScreen> {
  final backScenario = BackgroundScenario();
  final dragStart = DragStartScenario();
  final empty = EmptyScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              name: 'FIRST',
              scenario: backScenario,
              initialPosition: Offset.zero,
              width: 100,
              height: 100,
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            ),
            MultiActor(
              actors: [
                Actor.videoContol(
                  name: 'TARGET',
                  isInMultiActor: true,
                  scenario: empty,
                  initialPosition: const Offset(40, 680),
                  width: 100,
                  collider: RectangleCollider(
                    shape: RectangleColliderShape(
                      localPosition: const Offset(20, 50), // Actor 중심 기준 상대 위치
                      size: const Size(50, 50), // 콜라이더 크기
                    ),
                  ),
                ),
                Actor.videoContol(
                  name: 'CUP',
                  scenario: dragStart,
                  initialPosition: const Offset(365, 310),
                  width: 80,
                  isInMultiActor: true,
                  collider: RectangleCollider(
                    shape: RectangleColliderShape(
                      localPosition: const Offset(20, 50), // Actor 중심 기준 상대 위치
                      size: const Size(50, 50), // 콜라이더 크기
                    ),
                  ),
                  isChildTransparent: true,
                  child: Image.asset('assets/images/cup.webp'),
                ),
              ],
              allowInitialVisibility: false,
              allowContinueVisibility: false,
              doneOption: And.ONE_DONE,
            )
          ],
          playAssets: const ['assets/videos/coffe.mov'],
          isSequencedScene: true,
        ),
      ),
    );
  }
}

class EmptyScenario extends VideoScenarioController {
  @override
  Scenario create() {
    return Combine.and([]);
  }
}

class DragStartScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final dragStart = dragGestureDetector.start.event(id: 'DragStart');
    final playVideo = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          id: 'loop',
          state: EventState.start,
          from: 8640,
          to: 11960,
        )
        .showChild(
          state: EventState.start,
        );

    final startVideo = custom<EventStateInfo>(
      [dragStart],
      playVideo.toList(),
      max: EventStateInfo(
        state: EventState.start,
      ),
    );

    final dragX = dragGestureDetector.move.delta().toDouble.getX;
    final dragY = dragGestureDetector.move.delta().toDouble.getY;

    final moveX = Roles<double>().moveHorizontal().toList();
    final moveY = Roles<double>().moveVertical().toList();

    final mx = custom<double>([dragX], moveX, min: -3000, max: 3000);
    final my = custom<double>([dragY], moveY, min: -3000, max: 3000);

    final collision = collisionDetector.enter(opponents: ['TARGET']);
    final play = Roles<EventStateInfo>().playVideo(
      videoController,
      state: EventState.start,
      from: 13820,
    );
    final colli = custom<EventStateInfo>(
      [collision],
      play.toList(),
      max: EventStateInfo(state: EventState.start),
    );

    return Combine.next([
      startVideo,
      Combine.and(
        [
          Combine.and([mx, my]),
          colli,
        ],
        priorityOption: "Best",
      ),
    ]);
  }
}

class BackgroundScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final actorDetector = actorBuildDetector.event();
    final playAuto = Roles<EventStateInfo>().playVideo(
      videoController,
      id: 'back',
      state: EventState.start,
      to: 6120,
    );

    final actorAuto = custom<EventStateInfo>(
      [actorDetector],
      playAuto.toList(),
      max: EventStateInfo(state: EventState.start),
    );

    final videoDetector = videoPlayerDetector.timing(timing: 6120, id: 'back');
    final stopVideo = Roles<EventStateInfo>().playVideo(
      videoController,
      id: 'loop',
      state: EventState.end,
      from: 6120,
      to: 7000,
      loop: true,
    );

    final videoStop = custom<EventStateInfo>(
      [videoDetector],
      stopVideo.toList(),
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.next(
      [actorAuto, videoStop],
    );
  }
}
