import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  /// build 안에서 controller 인스턴스 생성하면, rebuild 시 모델이 재생성되어
  /// player로 넘어가는 value가 초기화 될 것임
  final preset = Preset();
  final customSign = CustomSign();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SafeArea(
      child: Scene(
        actors: [
          // Actor(
          //   // name: 'BOBBY',
          //   scenario: preset,
          //   allowInitialActing: true,
          //   allowInitialVisibility: true,
          //   allowContinueActing: true,
          //   allowContinueVisibility: true,
          //   child: const EmptyChild(),
          // ),
          Actor(
            // name: 'jaro',
            // target: 'BOBBY',
            initialPosition: const Offset(200, 0),
            scenario: customSign,
            child: const EmptyChild(),
          ),
        ],
      ),
    ));
  }
}

class Preset extends ScenarioController {
  @override
  Scenario create() {
    var a = TouchSign(this)
        .dragHorizontal(min: 0, max: 300)
        .rotateHorizontal()
        .generate();

    // var sign = dragGestureDetector // Detector
    //     .move
    //     .delta()
    //     .toDouble // Behavior(Module)
    //     .getX; // Translator
    // var sign = AccelerometerSign(this)
    //     .accelerometerX(min: 0, max: 300)
    //     .moveHorizontal()
    //     .generate();

    // var roles = Roles<double>().moveHorizontal().toList();

    // final one = custom<double>(
    //   [sign],
    //   roles,
    //   min: 0,
    //   max: 300,
    // );

    return Combine.and([
      a,
      // sign,
    ]);
  }
}

class CustomSign extends ScenarioController {
  @override
  Scenario create() {
    // var a = TouchSign(this)
    //     .dragHorizontal(min: 0, max: 300)
    //     .rotateHorizontal()
    //     .generate();

    // var sign = dragGestureDetector // Detector
    //     .move
    //     .delta() // Action
    //     .toDouble // Behavior(Module)
    //     .getX; // Translator

    var accelerometer = accelerometerDetector.motion.delta().toDouble.getX;

    var roles = Roles<double>().moveHorizontal().toList();

    final one = custom<double>(
      [accelerometer],
      roles,
      min: -200,
      max: 300,
    );
    return one;

    // return Combine.and([
    //   a,
    //   // one,
    // ]);
    // var sign = dragGestureDetector // Detector
    //     .move
    //     .delta() // Action
    //     .toDouble // Behavior(Module)
    //     .getX; // Translator

    // var roles = Roles<double>().moveHorizontal().toList();

    // final one = custom<double>(
    //   [
    //     sign,
    //   ],
    //   roles,
    //   min: 0,
    //   max: 300,
    // );

    // var sign2 = dragGestureDetector // Detector
    //     .move
    //     .delta() // Action
    //     .toDouble // Behavior(Module)
    //     .getX; // Translator

    // var roles2 = Roles<double>().rotateHorizontal().toList();

    // final two = custom<double>(
    //   [
    //     sign2,
    //   ],
    //   roles2,
    //   min: 0,
    //   max: 10000000000,
    // );

    // return Combine.and([one, two]);
  }
}

class EmptyChild extends StatelessWidget {
  const EmptyChild({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 180,
      height: 350,
      color: Colors.brown,
    );
  }
}
