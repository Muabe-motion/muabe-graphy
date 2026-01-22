// ignore_for_file: override_on_non_overriding_member

import 'package:quark/core/management/consume_controller.dart';
import 'package:quark/muabe_quark.dart';

class BoolAction extends ActionPlugin<bool> {
  BoolAction(super.value, {super.actionID});

  @override
  Comparison compare(ActionPlugin<bool> action) {
    return Comparison(
      value == action.value,
      action.value,
      action.value,
    );
  }

  @override
  BoolAction minus(ActionPlugin<bool> action) {
    return BoolAction(action.value);
  }

  @override
  BoolAction plus(ActionPlugin<bool> action) {
    return BoolAction(action.value);
  }
}
