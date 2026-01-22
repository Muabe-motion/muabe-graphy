import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
@RoleControllerType('videoController')
class PlayVideo extends Role<DoubleBehavior, double> with SkipFrameMixin {
  final VideoPlayerController controller;
  final String id;
  final double from;
  final double? to;

  PlayVideo(
    this.controller, {
    required this.id,
    required this.from,
    this.to,
    double? deadline,
  }) {
    this.deadline = deadline;
  }

  @override
  void role(double value) {
    controller.id = id;
    controller.pause();
    Role.removeAllListeners(controller.removeListener);

    final distance =
        ((module.maxBehavior - module.minBehavior) as DoubleBehavior)
            .value
            .abs();

    final duration = controller.duration;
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
@RoleControllerType('videoController')
class SeekVideo extends Role<EventStateBehavior, EventStateInfo>
    with SkipFrameMixin {
  final VideoPlayerController controller;
  final String id;
  final double to;
  final EventState state;

  SeekVideo(
    this.controller, {
    required this.id,
    required this.to,
    required this.state,
    double? deadline,
  }) {
    this.deadline = deadline;
  }

  @override
  void role(EventStateInfo value) {
    if (state == value.state) {
      controller.id = id;
      controller.pause();
      Role.removeAllListeners(controller.removeListener);

      controller.seekTo(
        Duration(
          milliseconds: to.toInt(),
        ),
      );
    }
  }
}

@RoleReflectable()
@RoleControllerType('videoController')
class PlayVideoEventState extends Role<EventStateBehavior, EventStateInfo>
    with SkipFrameMixin {
  final VideoPlayerController controller;
  final String id;
  final double? from;
  final double? to;
  final bool loop;
  final EventState state;

  PlayVideoEventState(
    this.controller, {
    required this.id,
    this.from,
    this.to,
    this.loop = false,
    required this.state,
  });

  @override
  void role(EventStateInfo value) {
    if (state == value.state) {
      controller.pause().then((_) {
        controller.id = id;
        Role.removeAllListeners(controller.removeListener);

        final startPosition = from == null
            ? controller.position.inMilliseconds.toDouble()
            : from!;
        final endPosition = to ?? controller.duration.inMilliseconds;

        if (startPosition == endPosition) return;
        controller
            .seekTo(
          Duration(
            milliseconds: startPosition.toInt(),
          ),
        )
            .then((_) {
          bool isLooping = false;

          void listener() {
            if (controller.position.inMilliseconds >= endPosition &&
                !isLooping) {
              if (loop) {
                isLooping = true;
                controller.pause().then((_) {
                  controller
                      .seekTo(
                    Duration(
                      milliseconds: startPosition.toInt(),
                    ),
                  )
                      .then((_) {
                    controller.play().then((_) {
                      isLooping = false;
                    });
                  });
                });
                return;
              } else {
                Role.removeAllListeners(controller.removeListener);
                controller.pause();

                actor.controller.sceneModel.onDoneScenario
                    ?.call(actor.actorName, actor.controller, true);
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
@RoleControllerType('videoController')
class StopVideoEventState extends Role<EventStateBehavior, EventStateInfo> {
  final VideoPlayerController controller;
  final EventState state;

  StopVideoEventState(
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

@RoleReflectable()
@RoleControllerType('videoController')
class PlayVideoBackEventState extends Role<EventStateBehavior, EventStateInfo>
    with SkipFrameMixin {
  final VideoPlayerController controller;
  final EventState state;
  final double offset;

  PlayVideoBackEventState(
    this.controller, {
    required this.state,
    required this.offset,
  });

  @override
  void role(EventStateInfo value) {
    if (state == value.state) {
      final duration = controller.duration;

      final current = 1 -
          (controller.position.inMilliseconds - offset) /
              duration.inMilliseconds;

      controller.seekTo(
        Duration(
          milliseconds: (current * (duration.inMilliseconds)).toInt(),
        ),
      );

      controller.play();
    }
  }
}

@RoleReflectable()
@RoleControllerType('videoController')
class ChangeVideo extends Role<EventStateBehavior, EventStateInfo> {
  final VideoPlayerController controller;
  final String id;
  final String asset;
  final double? from;
  final double? to;
  final bool loop;
  final bool autoStart;
  final EventState state;

  ChangeVideo(
    this.controller, {
    required this.id,
    required this.asset,
    this.from,
    this.to,
    this.loop = false,
    this.autoStart = true,
    required this.state,
  });

  @override
  void role(EventStateInfo value) {
    if (value.state == state) {
      controller.changeAsset(asset).then((_) {
        controller.id = id;
        Role.removeAllListeners(controller.removeListener);

        final startPosition = from == null
            ? controller.position.inMilliseconds.toDouble()
            : from!;
        final endPosition = to ?? controller.duration.inMilliseconds;

        if (startPosition == endPosition) return;
        controller
            .seekTo(
          Duration(
            milliseconds: startPosition.toInt(),
          ),
        )
            .then((_) {
          void listener() {
            if (controller.position.inMilliseconds >= endPosition) {
              if (loop) {
                controller.pause().then((_) {
                  controller
                      .seekTo(
                    Duration(
                      milliseconds: startPosition.toInt(),
                    ),
                  )
                      .then((_) {
                    controller.play();
                  });
                });
                return;
              } else {
                Role.removeAllListeners(controller.removeListener);
                controller.pause();

                actor.controller.sceneModel.onDoneScenario
                    ?.call(actor.actorName, actor.controller, true);
              }
            }
          }

          controller.addListener(listener);
          Role.addListener(listener);

          if (autoStart) {
            controller.play();
          }
        });
      });
    }
  }
}

@RoleReflectable()
@RoleControllerType('videoController')
class ChangeVideoIndex extends Role<EventStateBehavior, EventStateInfo> {
  final VideoPlayerController controller;

  final int index;
  final String id;
  final double? from;
  final double? to;
  final bool loop;
  final bool autoStart;
  final EventState state;

  ChangeVideoIndex(
    this.controller, {
    required this.index,
    required this.id,
    this.from,
    this.to,
    this.loop = false,
    this.autoStart = true,
    required this.state,
  });

  @override
  void role(EventStateInfo value) {
    if (value.state == state) {
      if (controller.playList.length <= index) return;

      controller.changeAsset(controller.playList[index]).then((_) {
        controller.id = id;
        Role.removeAllListeners(controller.removeListener);

        final startPosition = from == null
            ? controller.position.inMilliseconds.toDouble()
            : from!;
        final endPosition = to ?? controller.duration.inMilliseconds;

        if (startPosition == endPosition) return;
        controller
            .seekTo(
          Duration(
            milliseconds: startPosition.toInt(),
          ),
        )
            .then((_) {
          void listener() {
            if (controller.position.inMilliseconds >= endPosition) {
              if (loop) {
                controller.pause().then((_) {
                  controller
                      .seekTo(
                    Duration(
                      milliseconds: startPosition.toInt(),
                    ),
                  )
                      .then((_) {
                    controller.play();
                  });
                });
                return;
              } else {
                Role.removeAllListeners(controller.removeListener);
                controller.pause();

                actor.controller.sceneModel.onDoneScenario
                    ?.call(actor.actorName, actor.controller, true);
              }
            }
          }

          controller.addListener(listener);
          Role.addListener(listener);

          if (autoStart) {
            controller.play();
          }
        });
      });
    }
  }
}
