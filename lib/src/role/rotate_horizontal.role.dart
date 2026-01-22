// ignore_for_file: parameter_assignments

import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

/// TODO : 드래그 방향(좌/우) 상관없이 한 방향으로만 회전함 수정 필요
@RoleReflectable()
class RotateHorizontal extends Role<DoubleBehavior, double> {
  final double? maxDegree;

  RotateHorizontal({
    this.maxDegree,
    super.transformation,
  });

  @override
  void role(double value) {
    if (maxDegree != null) {
      final total = (module.maxBehavior.value as double) -
          (module.minBehavior.value as double);

      value = (value / total) * maxDegree!;
    }

    actor.setYDegree(value);
  }
}

@RoleReflectable()
class RotateHorizontalEventStateInfo
    extends AnimationRole<EventStateBehavior, EventStateInfo, double> {
  final double start;
  final double end;
  final EventState state;

  RotateHorizontalEventStateInfo({
    super.transformation,
    required this.start,
    required this.end,
    required this.state,
    super.duration,
  });

  @override
  void role(EventStateInfo value) {
    if (value.state == state) {
      animationController.forward(from: 0);
    }
  }

  @override
  Animation<double> animation() {
    return Tween<double>(
      begin: start,
      end: end,
    ).animate(
      animationController..duration = duration,
    );
  }

  @override
  Function() listener(Animation<double> animation) {
    return () {
      actor.setYDegree(animation.value);
    };
  }
}
