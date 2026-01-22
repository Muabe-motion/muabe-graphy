import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class GifSample extends StatefulWidget {
  const GifSample({super.key});

  @override
  State<GifSample> createState() => _GifSampleState();
}

class _GifSampleState extends State<GifSample> {
  final scenario = GifScenario();
  final test = Test();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.gif(
              scenario: scenario,
              asset: 'assets/gifs/524.gif',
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

class GifScenario extends GifScenarioController {
  @override
  Scenario create() {
    final dragVertical = dragGestureDetector.move.delta().toDouble.getY;
    final dragRole = Roles<double>()
        .playGif(
          gifController,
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
        .playGif(
          gifController,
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
