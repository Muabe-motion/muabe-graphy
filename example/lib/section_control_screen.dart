import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class SectionControlScreen extends StatelessWidget {
  const SectionControlScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final leftHandUpScenaio = LeftHandUpScenario();
    final rightHandUpScenario = RightHandUpScenario();
    final sitAndStandScenaio = SitAndStandScenario();
    final stretchScenario = StretchScenario();

    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              name: '1111',
              width: 720,
              height: 810,
              initialPosition: const Offset(0, 319),
              scenario: stretchScenario,
              sectionColor: Colors.green.withAlpha(125),
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            ),
            Actor.videoContol(
              width: 300,
              height: 90,
              initialPosition: const Offset(0, 720),
              scenario: leftHandUpScenaio,
              sectionColor: Colors.blueGrey.withAlpha(125),
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            ),
            Actor.videoContol(
              width: 295,
              height: 90,
              initialPosition: const Offset(422, 720),
              scenario: rightHandUpScenario,
              sectionColor: Colors.amber.withAlpha(125),
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            ),
            Actor.videoContol(
              width: 102,
              height: 810,
              initialPosition: const Offset(310, 319),
              scenario: sitAndStandScenaio,
              sectionColor: Colors.red.withAlpha(125),
              allowInitialVisibility: false,
              allowContinueVisibility: false,
            ),
          ],
          playAssets: const ['assets/videos/body.mp4'],
          isSequencedScene: true,
          onDoneScenario: (name, controller, [isPlayerDone]) {
            print(
                'actor name : $name, controller : ${controller.toString()}, isPlayerDone : $isPlayerDone');
          },
        ),
      ),
    );
  }
}

class LeftHandUpScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final dragHor =
        dragGestureDetector.move.delta(id: 'left-hand').toDouble.getY;
    final moveHor = Roles<double>()
        .moveVertical()
        .playVideo(
          videoController,
          from: 3520,
          to: 4650,
        )
        .toList();

    final moduleHor = custom<double>(
      [dragHor],
      moveHor,
      max: -430,
      min: 0,
    );

    return moduleHor;
  }
}

class RightHandUpScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final dragHor =
        dragGestureDetector.move.delta(id: 'right-hand').toDouble.getY;
    final moveHor = Roles<double>()
        .moveVertical()
        .playVideo(
          videoController,
          from: 210,
          to: 1580,
        )
        .toList();

    final moduleHor = custom<double>(
      [dragHor],
      moveHor,
      max: -430,
      min: 0,
    );

    return moduleHor;
  }
}

class SitAndStandScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final dragHor =
        dragGestureDetector.move.delta(id: 'sit-and-stand').toDouble.getY;
    final moveHor = Roles<double>()
        .playVideo(
          videoController,
          from: 11520,
          to: 14300,
        )
        .toList();

    final moduleVer = custom<double>(
      [dragHor],
      moveHor,
      max: 450,
      min: 0,
    );

    return moduleVer;
  }
}

class StretchScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final pinch = dragGestureDetector.pinch.scale(id: 'stretch').value;
    final moveHor = Roles<double>()
        .playVideo(
          videoController,
          from: 7240,
          to: 9250,
        )
        .toList();

    return custom<double>(
      [pinch],
      moveHor,
      min: 0,
      max: 1,
    );
  }
}
