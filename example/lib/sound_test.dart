import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class SoundTest extends StatefulWidget {
  const SoundTest({super.key});

  @override
  State<SoundTest> createState() => _SoundTestState();
}

class _SoundTestState extends State<SoundTest> {
  final scenario = SoundScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Scene(actors: [
        Actor(
          scenario: scenario,
          child: Container(
            width: 300,
            height: 300,
            color: Colors.red,
          ),
        )
      ]),
    );
  }
}

class SoundScenario extends ScenarioController {
  @override
  Scenario create() {
    var sign = soundDetector.listen
        .interpolate(accumulate: true, duration: const Duration(seconds: 2))
        .toDouble
        .value;
    var role = Roles<double>().rotateHorizontal().toList();

    return custom<double>([sign], role, min: 0, max: 40000000000000);
  }
}
