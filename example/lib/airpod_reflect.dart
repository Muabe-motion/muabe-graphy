import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:reflectable/reflectable.dart';

class ReflectAirpodScreen extends StatefulWidget {
  const ReflectAirpodScreen({super.key});

  @override
  State<ReflectAirpodScreen> createState() => _ReflectAirpodScreenState();
}

class _ReflectAirpodScreenState extends State<ReflectAirpodScreen> {
  VideoScenarioController? videoScenriocontroller;

  final roleRegistry = {};

  @override
  void initState() {
    super.initState();

    /// roleRegistry 등록
    for (var annotatedClass in roleReflectable.annotatedClasses) {
      roleRegistry.putIfAbsent(
        annotatedClass.simpleName,
        () => annotatedClass.reflectedType,
      );
    }

    final classMirror = scenarioControllerReflectable
        .reflectType(VideoScenarioControllerInterface) as ClassMirror;
    final instance = classMirror.newInstance('', []);

    final controllerMirror = scenarioControllerReflectable.reflect(instance);

    controllerMirror.invokeSetter('generator', () {
      /// ========== Sign 설정(chaining) ==========
      ///
      /// tapGestureDetector
      final detector = controllerMirror.invokeGetter('tapGestureDetector');
      final detectorMirror = scenarioControllerReflectable.reflect(detector!);

      /// tapUp
      final method = detectorMirror.invokeGetter('tapUp');
      final methodMirror = scenarioControllerReflectable.reflect(method!);

      /// event()
      var sign = methodMirror.invoke('event', []);

      /// ========== Role 설정 ==========
      ///
      /// videoController
      final videoController = controllerMirror.invokeGetter('videoController');

      /// playVideo
      final playVideo = roleRegistry['PlayVideoEventState'];
      final playVideoClassMirror =
          roleReflectable.reflectType(playVideo) as ClassMirror;
      final playVideoInstance = playVideoClassMirror.newInstance('', [
        videoController
      ], {
        #state: EventState.end,
        // #from: 0.0,
        // #to: 2000,
        // #loop: true,
      }) as Role;

      /// ========== custom 호출 ==========
      ///
      return controllerMirror.invoke(
        'refelctionCustom',
        [
          [sign],
          [playVideoInstance],
        ],
        {
          #max: EventStateInfo(state: EventState.end),
        },
      ) as Scenario;
    });

    setState(() {
      videoScenriocontroller = instance as VideoScenarioController;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (videoScenriocontroller == null) return const SizedBox.shrink();
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Scene(
          actors: [
            Actor.video(
              scenario: videoScenriocontroller!,
              playAssets: const ['assets/videos/airpod.mp4'],
              width: MediaQuery.of(context).size.width,
              initialPosition: Offset(
                0,
                MediaQuery.of(context).size.height / 2 - 260,
              ),
            )
          ],
        ),
      ),
    );
  }
}
