import 'package:flutter/material.dart';
import 'package:graphy/src/model/models.dart';
import 'package:graphy/src/scenario.dart';

/// Scene 내부에서 actor간 관계 설정을 위한 정보를 담고 있는 클래스
class ActorInfo {
  final String name;
  final BuildContext context;
  final ScenarioController controller;
  final ActorModel model;
  final Map<String, Scenario> scenarios = {};

  ActorInfo({
    required this.name,
    required this.context,
    required this.controller,
    required this.model,
  });
}
