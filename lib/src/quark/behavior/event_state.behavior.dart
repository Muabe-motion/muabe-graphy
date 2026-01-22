import 'package:graphy/graphy.dart';
import 'package:quark/core/management/consume_controller.dart';

import 'package:quark/muabe_quark.dart';

class EventStateBehavior extends Behavior<EventStateInfo> {
  EventStateBehavior(super.value);

  EventStateBehavior.infinity({super.behaviorID}) : super.infinity();

  @override
  Comparison compare(Behavior<EventStateInfo> behavior) {
    return Comparison(
      value == behavior.value,
      false,
      false,
    );
  }

  @override
  EventStateBehavior createInstance(Behavior<EventStateInfo> behavior) {
    return EventStateBehavior(behavior.value);
  }

  @override
  EventStateBehavior minus(Behavior<EventStateInfo> behavior) {
    return EventStateBehavior(behavior.value);
  }

  @override
  EventStateBehavior plus(Behavior<EventStateInfo> behavior) {
    return EventStateBehavior(behavior.value);
  }
}
