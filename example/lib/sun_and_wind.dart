import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class SunAndWind extends StatefulWidget {
  const SunAndWind({super.key});

  @override
  State<SunAndWind> createState() => _SunAndWindState();
}

class _SunAndWindState extends State<SunAndWind> {
  final intro = IntroScenario();
  final wind = WindScenario();
  final blow = BlowScenario();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: Scene(
        background: [
          Background(
            asset: 'assets/sun_wind/windAndSun_S1_b_BG_v1.jpg',
            // postLayer: [
            // WebPLayer(
            //   asset: 'assets/sun_wind/windAndSun_S1_b_pig_v1.webp',
            // ),
            // WebPLayer(
            //   asset: 'assets/sun_wind/windAndSun_S1_b_man_v1.webp',
            //   autostart: Autostart.once,
            // ),
            // WebPLayer(
            //   asset: 'assets/sun_wind/windAndSun_S1_b_sun_v1.webp',
            // ),
            // WebPLayer(
            //   asset: 'assets/sun_wind/windAndSun_S1_b_wind_v1.webp',
            // ),
            // ],
          ),
        ],
        actors: [
          // Actor.video(
          //   scenario: intro,
          //   asset: 'assets/videos/intro.mp4',
          //   width: MediaQuery.of(context).size.width,
          //   allowInitialVisibility: false,
          //   allowContinueVisibility: false,
          // ),
          // Actor.gif(
          //   scenario: wind,
          //   asset: 'assets/gifs/inhale2.gif',
          //   width: MediaQuery.of(context).size.width,
          //   allowInitialVisibility: false,
          //   allowContinueVisibility: false,
          // ),
          // Actor.gif(
          //   scenario: blow,
          //   asset: 'assets/gifs/blow.gif',
          //   width: MediaQuery.of(context).size.width,
          //   allowInitialVisibility: false,
          // ),
        ],
        isSequencedScene: true,
      ),
    );
  }
}

class IntroScenario extends VideoScenarioController {
  @override
  Scenario create() {
    final initShow = actorBuildDetector.event();
    final initPlay = Roles<EventStateInfo>()
        .playVideo(videoController, state: EventState.start)
        .toList();

    final video = videoPlayerDetector.event();

    return Combine.next([
      custom([initShow], initPlay, max: EventState.start),
      custom<EventStateInfo>(
        [video],
        [],
        max: EventStateInfo(
          state: EventState.end,
        ),
      )
    ]);
  }
}

class WindScenario extends GifScenarioController {
  @override
  Scenario create() {
    final initShow = actorBuildDetector.event();
    final initPlay = Roles<EventStateInfo>()
        .playGifLoop(gifController,
            autoPlayFrom: 0, autoPlayTo: 0.45, state: EventState.start)
        .toList();

    final initAutoPlay = custom<EventStateInfo>(
      [initShow],
      initPlay,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );

    final drag = dragGestureDetector.move.delta().toDouble.getX;
    final play =
        Roles<double>().playGif(gifController, start: 0.45, end: 1).toList();
    final dragPlay = custom<double>([drag], play, min: 0, max: -400);

    return Combine.next([initAutoPlay, dragPlay]);
  }
}

class BlowScenario extends GifScenarioController {
  @override
  Scenario create() {
    final initShow = actorBuildDetector.event();
    final initPlay = Roles<EventStateInfo>()
        .playGif(gifController, state: EventState.start)
        .toList();

    return custom<EventStateInfo>(
      [initShow],
      initPlay,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );
  }
}
