import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class RaccoonMan2 extends StatefulWidget {
  const RaccoonMan2({super.key});

  @override
  State<RaccoonMan2> createState() => _RaccoonMan2State();
}

class _RaccoonMan2State extends State<RaccoonMan2> {
  @override
  Widget build(BuildContext context) {
    final buzzing1 = BuzzingScenario1();
    final buzzing2 = BuzzingScenario2();
    final buzzing3 = BuzzingScenario3();
    final buzzing4 = BuzzingScenario4();
    final buzzing5 = BuzzingScenario5();
    final buzzing6 = BuzzingScenario6();

    return Scaffold(
      body: SafeArea(
        child: Scene(
          background: const [
            Background(
              asset: 'assets/images/raccoon/#3.PNG',
            ),
            Background(
              asset: 'assets/images/raccoon/#4.PNG',
            ),
          ],
          actors: [
            Actor(
              scenario: buzzing1,
              initialPosition: const Offset(320, 510),
              width: 95,
              height: 55,
              child: Image.asset(
                'assets/images/raccoon/chestnut_text.png',
              ),
            ),
            Actor(
              scenario: buzzing2,
              initialScale: 1.2,
              width: 95,
              height: 55,
              initialPosition: const Offset(561, 620),
              child: Image.asset(
                'assets/images/raccoon/chestnut_text.png',
              ),
            ),
            Actor(
              scenario: buzzing3,
              initialScale: 1.1,
              width: 95,
              height: 55,
              initialPosition: const Offset(781, 547),
              child: Image.asset(
                'assets/images/raccoon/chestnut_text.png',
              ),
            ),
            Actor(
              scenario: buzzing4,
              initialScale: 0.6,
              width: 95,
              height: 55,
              zAxisCorrection: 10,
              initialPosition: const Offset(869, 507),
              child: Image.asset(
                'assets/images/raccoon/chestnut_text.png',
              ),
            ),
            Actor(
              scenario: buzzing5,
              width: 95,
              height: 55,
              initialPosition: const Offset(1000, 668),
              child: Image.asset(
                'assets/images/raccoon/chestnut_text.png',
              ),
            ),
            Actor(
              scenario: buzzing6,
              initialScale: 1.1,
              width: 95,
              height: 55,
              zAxisCorrection: -10,
              initialPosition: const Offset(1500, 540),
              child: Image.asset(
                'assets/images/raccoon/chestnut_text.png',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class BuzzingScenario1 extends ScenarioController {
  @override
  Scenario create() {
    var touchStart = actorBuildDetector.event(id: 'hi');

    var roleWaddle = Roles<EventStateInfo>()
        .growAndShrink(
          duration: const Duration(
            milliseconds: 600,
          ),
          trigger: EventState.start,
          curve: Curves.easeInOut,
          start: -0.5,
          end: -0.1,
        )
        .toList();

    return custom<EventStateInfo>(
      [
        touchStart,
      ],
      roleWaddle,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );
  }
}

class BuzzingScenario2 extends ScenarioController {
  @override
  Scenario create() {
    var touchStart = actorBuildDetector.event();
    var roleWaddle = Roles<EventStateInfo>()
        .growAndShrink(
          duration: const Duration(
            milliseconds: 700,
          ),
          trigger: EventState.start,
          curve: Curves.easeInOut,
          start: -0.5,
          end: 0.2,
        )
        .toList();

    return custom<EventStateInfo>(
      [
        touchStart,
      ],
      roleWaddle,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );
  }
}

class BuzzingScenario3 extends ScenarioController {
  @override
  Scenario create() {
    var touchStart = actorBuildDetector.event();
    var roleWaddle = Roles<EventStateInfo>()
        .growAndShrink(
          duration: const Duration(
            milliseconds: 480,
          ),
          trigger: EventState.start,
          curve: Curves.easeInOut,
          start: -0.4,
          end: 0.1,
        )
        .toList();

    return custom<EventStateInfo>(
      [
        touchStart,
      ],
      roleWaddle,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );
  }
}

class BuzzingScenario4 extends ScenarioController {
  @override
  Scenario create() {
    var touchStart = actorBuildDetector.event();
    var roleWaddle = Roles<EventStateInfo>()
        .growAndShrink(
          duration: const Duration(
            milliseconds: 490,
          ),
          trigger: EventState.start,
          curve: Curves.easeInOut,
          start: -0.3,
          end: 0.2,
        )
        .toList();

    return custom<EventStateInfo>(
      [
        touchStart,
      ],
      roleWaddle,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );
  }
}

class BuzzingScenario5 extends ScenarioController {
  @override
  Scenario create() {
    var touchStart = actorBuildDetector.event();
    var roleWaddle = Roles<EventStateInfo>()
        .growAndShrink(
          duration: const Duration(
            milliseconds: 550,
          ),
          trigger: EventState.start,
          curve: Curves.easeInOut,
          start: -0.5,
          end: -0.1,
        )
        .toList();

    return custom<EventStateInfo>(
      [
        touchStart,
      ],
      roleWaddle,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );
  }
}

class BuzzingScenario6 extends ScenarioController {
  @override
  Scenario create() {
    var touchStart = actorBuildDetector.event();
    var roleWaddle = Roles<EventStateInfo>()
        .growAndShrink(
          duration: const Duration(
            milliseconds: 600,
          ),
          trigger: EventState.start,
          curve: Curves.easeInOut,
          start: -0.5,
          end: -0.1,
        )
        .toList();

    return custom<EventStateInfo>(
      [
        touchStart,
      ],
      roleWaddle,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );
  }
}
