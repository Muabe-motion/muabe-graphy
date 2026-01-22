import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
@RoleControllerType('controller')
class PlayTransparentVideo extends Role<DoubleBehavior, double>
    with SkipFrameMixin {
  final TransparentVideoPlayerController controller;
  final double from;
  final double? to;

  PlayTransparentVideo(
    this.controller, {
    required this.from,
    required this.to,
  });

  @override
  void role(double value) {
    controller.pause();
    Role.removeAllListeners(controller.removeListener);

    final distance =
        ((module.maxBehavior - module.minBehavior) as DoubleBehavior)
            .value
            .abs();

    final duration = controller.value.duration;
    final ratio =
        ((to ?? duration.inMilliseconds) - from) / duration.inMilliseconds;

    final double val = value.abs() / distance * ratio;
    final target = (duration.inMilliseconds * val + from).toInt();

    if (!shouldSkipFrame(to?.toInt() ?? duration.inMilliseconds, target)) {
      controller.seekTo(
        Duration(
          milliseconds: target,
        ),
      );
    }
  }
}

@RoleReflectable()
@RoleControllerType('controller')
class PlayTransparentVideoEventState
    extends Role<EventStateBehavior, EventStateInfo> with SkipFrameMixin {
  final TransparentVideoPlayerController controller;
  final double? from;
  final double? to;
  final bool loop;
  final EventState state;

  PlayTransparentVideoEventState(
    this.controller, {
    required this.from,
    required this.to,
    required this.loop,
    required this.state,
  });

  @override
  void role(EventStateInfo value) {
    if (state == value.state) {
      controller.pause().then((_) {
        Role.removeAllListeners(controller.removeListener);
        final startPosition = from ?? controller.value.position.inMilliseconds;
        final endPosition = to ?? controller.value.duration.inMilliseconds;

        if (startPosition == endPosition) return;

        controller
            .seekTo(Duration(milliseconds: startPosition.toInt()))
            .then((_) {
          void listener() {
            if (controller.value.position.inMilliseconds >= endPosition) {
              if (loop) {
                controller.pause().then((_) {
                  controller
                      .seekTo(Duration(milliseconds: startPosition.toInt()))
                      .then((_) {
                    controller.play();
                  });
                });

                return;
              } else {
                Role.removeAllListeners(controller.removeListener);
                controller.pause();

                actor.controller.sceneModel.onDoneScenario?.call(
                  actor.actorName,
                  actor.controller,
                  true,
                );
              }
            }
          }

          controller.addListener(listener);
          Role.addListener(listener);
          controller.play();
        });
      });
    }
  }
}

@RoleReflectable()
@RoleControllerType('controller')
class StopTransparentVideoEventState
    extends Role<EventStateBehavior, EventStateInfo> {
  final TransparentVideoPlayerController controller;
  final EventState state;

  StopTransparentVideoEventState(
    this.controller, {
    required this.state,
  });

  @override
  void role(EventStateInfo value) {
    if (state == value.state) {
      controller.pause();
    }
  }
}
