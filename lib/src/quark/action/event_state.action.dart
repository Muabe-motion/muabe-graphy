// ignore_for_file: override_on_non_overriding_member

import 'package:graphy/graphy.dart';
import 'package:quark/core/management/consume_controller.dart';
import 'package:quark/muabe_quark.dart';

class EventStateAction extends ActionPlugin<EventStateInfo> {
  EventStateAction(super.value, {super.actionID});

  /// TODO 이런 enum type의 경우 사칙연산 어떻게 할거야?
  @override
  Comparison compare(ActionPlugin<EventStateInfo> action) {
    return Comparison(
      value == action.value,
      (value.sourcePriority ?? 0) > (action.value.sourcePriority ?? 0),
      (value.sourcePriority ?? 0) < (action.value.sourcePriority ?? 0),
    );
  }

  @override
  EventStateAction minus(ActionPlugin<EventStateInfo> action) {
    return EventStateAction(action.value);
  }

  @override
  EventStateAction plus(ActionPlugin<EventStateInfo> action) {
    return EventStateAction(action.value);
  }
}
