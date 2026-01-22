// ignore_for_file: override_on_non_overriding_member

import 'package:quark/core/management/consume_controller.dart';
import 'package:quark/muabe_quark.dart';

class IntAction extends ActionPlugin<int> {
  IntAction(super.value, {super.actionID});

  @override
  Comparison compare(ActionPlugin<int> action) {
    return Comparison(
      value == action.value,
      value > action.value,
      value < action.value,
    );
  }

  @override
  IntAction minus(ActionPlugin<int> action) {
    return IntAction(value - action.value);
  }

  @override
  IntAction plus(ActionPlugin<int> action) {
    return IntAction(value + action.value);
  }
}
