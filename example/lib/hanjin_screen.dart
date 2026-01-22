import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class HanjinScreen extends StatefulWidget {
  const HanjinScreen({super.key});

  @override
  State<HanjinScreen> createState() => _HanjinScreenState();
}

class _HanjinScreenState extends State<HanjinScreen> {
  final scenario = LongPressScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              scenario: scenario,
              width: 220,
              height: 220,
              initialPosition: const Offset(0, 0),
              isExpand: true,
              // sectionColor: Colors.amber.withOpacity(0.5),
            ),
          ],
          playAssets: const ['assets/videos/hanjin.mp4'],
        ),
      ),
    );
  }
}

class LongPressScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final long = longPressGestureDetector.longPress.hold().value;
    final play =
        Roles<double>().playVideo(videoController, from: 0, to: 1280).toList();

    return custom<double>([long], play, min: 0, max: 2000);
  }
}
