import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
class GrowAndShrink
    extends AnimationRole<EventStateBehavior, EventStateInfo, double> {
  final EventState trigger;
  final Curve curve;
  final double start;
  final double end;

  GrowAndShrink({
    super.duration,
    required this.trigger,
    required this.curve,
    required this.start,
    required this.end,
  });

  @override
  Animation<double> animation() {
    return Tween<double>(begin: start, end: end).animate(
      CurvedAnimation(
        parent: animationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  Function() listener(Animation<double> animation) {
    return () {
      actor.setScale(animation.value);
    };
  }

  @override
  void role(EventStateInfo value) {
    if (value.state == trigger) {
      animationController.forward();
      animationController.repeat(reverse: true);
    }
  }
}
