// ignore_for_file: unreachable_from_main

import 'package:graphy/graphy.dart' hide And;
import 'package:graphy/src/scenario/scenario_controller.dart';
import 'package:quark/muabe_quark.dart';
import 'package:reflectable/reflectable.dart';

@CombineReflectable()
class Combine {
  static Scenario or(List<Element> list) {
    return Compound(list.hashCode.toString(), Or())..combine(list);
  }

  static Scenario and(
    List<Element> list, {
    String priorityOption = And.PRIORITY_BEST,
    String doneOption = And.ALL_DONE,
  }) {
    return Compound(
      list.hashCode.toString(),
      And(priorityOption: priorityOption)..doneOption = doneOption,
    )..combine(list);
  }

  static Scenario next(List<Element> list) {
    return Compound(list.hashCode.toString(), Next())..combine(list);
  }

  static String get priorityBest => And.PRIORITY_BEST;
  static String get priorityWorst => And.PRIORITY_WORST;
  static String get priorityAverage => And.PRIORITY_AVERAGE;

  /// reflection 하기 위한 Combine.or 인스턴스 메소드
  Scenario combineOr(List<Element> list, {String? priorityOption}) =>
      Combine.or(list);

  /// reflection 하기 위한 Combine.and 인스턴스 메소드
  Scenario combineAnd(List<Element> list,
          {String? priorityOption, String? doneOption}) =>
      Combine.and(
        list,
        priorityOption: priorityOption ?? And.PRIORITY_BEST,
        doneOption: doneOption ?? And.ALL_DONE,
      );

  /// reflection 하기 위한 Combine.next 인스턴스 메소드
  Scenario combineNext(List<Element> list, {String? priorityOption}) =>
      Combine.next(list);
}

class CombineReflectable extends Reflectable {
  const CombineReflectable()
      : super(
          invokingCapability,
        );
}

const combineReflectable = CombineReflectable();

void main() {}
