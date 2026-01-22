import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
class MoveVerticalRole extends Role<DoubleBehavior, double> {
  MoveVerticalRole({super.transformation});

  @override
  void role(double value) {
    final Offset position = actor.currentPosition;
    final Offset initialPosition = actor.initialPosition;

    actor.changePosition(
      Offset(position.dx, initialPosition.dy + value),
    );
  }
}
