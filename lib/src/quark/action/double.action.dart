// ignore_for_file: override_on_non_overriding_member

import 'package:quark/core/management/consume_controller.dart';
import 'package:quark/muabe_quark.dart';

class DoubleAction extends ActionPlugin<double> {
  DoubleAction(super.value, {super.actionID});

  @override
  Comparison compare(ActionPlugin<double> action) {
    return Comparison(
      value == action.value,
      value > action.value,
      value < action.value,
    );
  }

  @override
  DoubleAction minus(ActionPlugin<double> action) {
    return DoubleAction(value - action.value);
  }

  @override
  DoubleAction plus(ActionPlugin<double> action) {
    return DoubleAction(value + action.value);
  }
}
