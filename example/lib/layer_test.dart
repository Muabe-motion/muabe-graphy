import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class LayerTestScreen extends StatefulWidget {
  const LayerTestScreen({super.key});

  @override
  State<LayerTestScreen> createState() => _LayerTestScreenState();
}

class _LayerTestScreenState extends State<LayerTestScreen> {
  final video = LongPressScenario();
  final transparent = LongPressScenario2();
  final move = LongPressScenario3();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayerScene(
          resolution: const Size(784, 1168),
          layers: [
            LayerWidget(
              actors: [
                Actor.videoContol(
                  scenario: video,
                  initialPosition: Offset.zero,
                  isExpand: true,
                  sectionColor: Colors.amber.withValues(alpha: 0.3),
                )
              ],
              // asset: 'assets/videos/poop_explorers_fixed.mp4',
              asset: 'assets/videos/test/back_winter.mp4',
            ),
            LayerWidget.transparent(
              actors: [
                Actor.layerControl(
                  scenario: transparent,
                  initialPosition: const Offset(200, 300),
                  width: 500,
                  height: 700,
                  // initialPosition: const Offset(540, 180),
                  // width: 300,
                  // height: 500,
                  sectionColor: Colors.purple.withValues(alpha: 0.5),
                )
              ],
              asset: 'assets/videos/test/character.mp4',
            ),
          ],
          actors: [
            Actor.layer(
              scenario: move,
              asset: 'assets/videos/test/coffe.mp4',
              initialPosition: const Offset(200, 980),
              width: 250,
              height: 250,
              // initialPosition: const Offset(540, 600),
              // width: 150,
              // height: 150,
            ),
          ],
        ),
      ),
    );
  }
}

class LongPressScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final long = tapGestureDetector.tapUp.event();
    final play = Roles<EventStateInfo>()
        .playVideo(
          videoController,
          state: EventState.end,
          loop: true,
        )
        .toList();

    return custom<EventStateInfo>(
      [long],
      play,
      max: EventStateInfo(state: EventState.idle),
    );
  }
}

class LongPressScenario2 extends TransparentVideoScenarioController {
  @override
  Scenario create() {
    final long = tapGestureDetector.tapUp.event();
    final play = Roles<EventStateInfo>()
        .playTransparentVideo(controller, state: EventState.end)
        .toList();

    return custom<EventStateInfo>(
      [long],
      play,
      max: EventStateInfo(state: EventState.idle),
    );
  }
}

class LongPressScenario3 extends TransparentVideoScenarioController {
  @override
  Scenario create() {
    final long = dragGestureDetector.move.delta().toDouble.getX;
    final play = Roles<double>().moveHorizontal().toList();

    return custom<double>([long], play, min: 0, max: 2000);
  }
}
