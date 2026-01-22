import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
class ShowRole
    extends AnimationRole<EventStateBehavior, EventStateInfo, double> {
  final EventState trigger;
  final Curve curve;

  ShowRole({
    super.duration,
    required this.trigger,
    required this.curve,
  });

  @override
  void role(EventStateInfo value) {
    if (value.state == trigger) {
      animationController.forward();
    }
  }

  @override
  Animation<double> animation() {
    return CurvedAnimation(
      parent: animationController,
      curve: curve,
    );
  }

  @override
  Function() listener(Animation<double> animation) {
    return () {
      actor.setScale(animation.value);
    };
  }
}
