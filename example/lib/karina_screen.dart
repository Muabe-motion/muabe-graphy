import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class KarinaScreen extends StatefulWidget {
  const KarinaScreen({super.key});

  @override
  State<KarinaScreen> createState() => _KarinaScreenState();
}

class _KarinaScreenState extends State<KarinaScreen> {
  final touchScenrio = TouchScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: VideoScene.asset(
          actors: [
            Actor.videoContol(
              width: 220,
              height: 220,
              initialPosition: const Offset(825, 882),
              scenario: touchScenrio,
              // sectionColor: Colors.amber.withOpacity(0.5),
            ),
          ],
          playAssets: const ['assets/videos/karina_full.mp4'],
          // autoPlay: true,
          // autoPlayFrom: 0.0,
          // autoPlayTo: 0.5,
          // loop: true,
        ),
      ),
    );
  }
}

class TouchScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final touch = tapGestureDetector.tapUp.event();
    final playVideo = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          state: EventState.end,
          from: 4240,
        )
        .toList();

    return custom<EventStateInfo>(
      [touch],
      playVideo,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );
  }
}
