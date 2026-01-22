import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class WebPSample extends StatefulWidget {
  const WebPSample({super.key});

  @override
  State<WebPSample> createState() => _WebPSampleState();
}

class _WebPSampleState extends State<WebPSample> {
  final scenario = WebPScenario();
  final test = Test();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.webP(
              scenario: scenario,
              asset: 'assets/webps/space.webp',
              width: MediaQuery.of(context).size.width,
            ),
            Actor(
              scenario: test,
              initialPosition: const Offset(80, 400),
              child: const Text(
                '나 오재웅 꼬ㅊ을 든 남자지',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Test extends ScenarioController {
  @override
  Scenario create() {
    return Combine.and([]);
  }
}

class WebPScenario extends WebPScenarioController {
  @override
  Scenario create() {
    final dragVertical = dragGestureDetector.move.delta().toDouble.getY;
    final dragRole = Roles<double>()
        .playWebP(
          webPController,
          start: 0,
          end: 0.6,
        )
        .toList();

    final gif1 = custom<double>(
      [dragVertical],
      dragRole,
      min: 0,
      max: 200,
    );

    final rub = dragGestureDetector.move.rub().value;

    final rubRole = Roles<double>()
        .playWebP(
          webPController,
          start: 0.6,
          end: 1,
        )
        .toList();

    final gif2 = custom<double>(
      [
        rub,
      ],
      rubRole,
      min: 0,
      max: 1500,
    );

    return Combine.next([gif1, gif2]);
  }
}
