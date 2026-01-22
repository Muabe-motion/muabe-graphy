import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
@RoleControllerType('lottieController')
class PlayLottie extends Role<DoubleBehavior, double> {
  final AnimationController controller;
  final double loopSize;

  PlayLottie(
    this.controller, {
    required this.loopSize,
  });

  @override
  void role(double value) {
    final val = value / loopSize;

    controller.value = val % 1;
  }
}
