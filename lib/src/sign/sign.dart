import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:quark/core/combination.dart';
import 'package:quark/core/module.dart';

/// Sign
/// 사용자 입력과 입력의 해석부(Tanslator) 설정을 위한
/// 인터페이스를 제공하는 클래스

class RawSign<T extends Detector, B> {
  final T detector;
  final String actionID;
  Translator<ActionPlugin, Behavior<B>>? translator;

  RawSign({
    required this.detector,
    required this.actionID,
  });
}

class Sign<T> extends RawSign {
  final Module module;
  final Roles<T> roles;

  Sign({
    required super.detector,
    required this.module,
    required this.roles,
    required super.actionID,
  }) {
    roles.sign = this;
  }
}
