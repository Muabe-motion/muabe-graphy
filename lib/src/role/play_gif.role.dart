import 'package:gif/gif.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
@RoleControllerType('gifController')
class PlayGif extends Role<DoubleBehavior, double> {
  final GifController controller;
  final double start;
  final double end;

  PlayGif(
    this.controller, {
    required this.start,
    required this.end,
  });

  @override
  void role(double value) {
    final distance = module.maxBehavior.value as double;

    final double val = value / distance * (end - start) + start;

    controller.value = val;
  }
}

@RoleReflectable()
@RoleControllerType('gifController')
class PlayGifLoop extends Role<EventStateBehavior, EventStateInfo> {
  final GifController controller;
  final double autoPlayFrom;
  final double autoPlayTo;
  final double loopFrom;
  final double loopTo;
  final EventState state;

  PlayGifLoop(
    this.controller, {
    required this.autoPlayFrom,
    required this.autoPlayTo,
    required this.loopFrom,
    required this.loopTo,
    required this.state,
  });

  @override
  void role(EventStateInfo value) {
    void listener() {
      if (controller.value >= autoPlayTo) {
        controller.stop();
        controller.reset();
        controller.removeListener(listener);

        controller.animateTo(loopFrom).then((_) {
          controller.addListener(loopListener);
          actor.gifControllerListeners.add(loopListener);

          controller.forward();
        });
      }
    }

    controller.addListener(listener);
    actor.gifControllerListeners.add(listener);

    if (value.state == state) {
      controller.forward(from: actor.gifControllerPrevPosition ?? autoPlayFrom);
    }
  }

  void loopListener() {
    if (controller.value >= loopTo) {
      controller.stop();
      controller.reset();
      controller.animateTo(loopFrom).then((_) {
        controller.forward();
      });
    }
  }
}

@RoleReflectable()
@RoleControllerType('gifController')
class StopGif extends Role<EventStateBehavior, EventStateInfo> {
  final GifController controller;
  final EventState state;

  StopGif(this.controller, {required this.state});

  @override
  void role(EventStateInfo value) {
    if (value.state == state) {
      controller.stop();
      actor.gifControllerPrevPosition = controller.value;

      for (final listener in actor.gifControllerListeners) {
        controller.removeListener(listener);
      }
      actor.gifControllerListeners.clear();
    }
  }
}

@RoleReflectable()
@RoleControllerType('gifController')
class PlayGifEventState extends Role<EventStateBehavior, EventStateInfo> {
  final GifController controller;

  final EventState state;

  PlayGifEventState(this.controller, {required this.state});

  @override
  void role(EventStateInfo value) {
    if (value.state == state) {
      controller.forward();
    }
  }
}
