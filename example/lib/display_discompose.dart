import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class DisplayDiscompose extends StatefulWidget {
  const DisplayDiscompose({super.key});

  @override
  State<DisplayDiscompose> createState() => _DisplayDiscomposeState();
}

class _DisplayDiscomposeState extends State<DisplayDiscompose> {
  final dicomposeScenario = DicomposeScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.video(
              scenario: dicomposeScenario,
              playAssets: const ['assets/videos/display-dicompose.mp4'],
              width: MediaQuery.of(context).size.width,
              initialPosition: Offset(
                0,
                (MediaQuery.of(context).size.height - 393) / 2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DicomposeScenario extends VideoScenarioController {
  @override
  Scenario create() {
    var dragHor = dragGestureDetector.move.delta().toDouble.getX;
    var horMove = Roles<double>()
        .playVideo(
          videoController,
          from: 0,
          to: 2440,
        )
        .toList();

    final one = custom<double>(
      [dragHor],
      horMove,
      min: 0,
      max: 100,
    );

    var pinch = dragGestureDetector.pinch.scale().value;
    var dicompose = Roles<double>()
        .playVideo(
          videoController,
          from: 2440,
          to: 5320,
        )
        .toList();

    final two = custom<double>(
      [pinch],
      dicompose,
      min: 0,
      max: 2,
    );

    return Combine.next([
      one,
      two,
    ]);
  }
}
