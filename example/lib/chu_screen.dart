import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class ChuScreen extends StatefulWidget {
  const ChuScreen({super.key});

  @override
  State<ChuScreen> createState() => _CuyScreenState();
}

class _CuyScreenState extends State<ChuScreen> {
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
          playAssets: const ['assets/videos/chu.mp4'],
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
        Roles<double>().playVideo(videoController, from: 0, to: 3600).toList();

    return custom<double>([long], play, min: 0, max: 2000);
  }
}
