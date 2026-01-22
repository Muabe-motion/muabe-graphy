import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
class WaddleRole
    extends AnimationRole<EventStateBehavior, EventStateInfo, double> {
  final List<double> routine;
  final double start;
  final EventState? on;
  final EventState? off;

  WaddleRole({
    required this.routine,
    required this.start,
    super.duration,
    this.on,
    this.off,
    super.transformation,
  }) {
    routine.insert(0, start);
    routine.add(start);
  }

  @override
  void role(EventStateInfo value) {
    if (on != null && on == value.state) {
      animationController.repeat();
      return;
    }

    if (off != null && off == value.state) {
      animationController.stop();
      return;
    }
  }

  @override
  Animation<double> animation() {
    final List<TweenSequenceItem<double>> item = [];

    for (var i = 0; i < routine.length - 1; i++) {
      item.add(
        TweenSequenceItem<double>(
          tween: Tween<double>(
            begin: routine[i],
            end: routine[i + 1],
          ),
          weight: 1,
        ),
      );
    }

    return TweenSequence<double>(
      item,
    ).animate(
      animationController..duration = duration,
    );
  }

  @override
  Function() listener(Animation<double> animation) {
    return () {
      actor.setZDegree(animation.value);
    };
  }
}
