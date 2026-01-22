import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/action/actions.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:quark/muabe_quark.dart';

class EventStateTranslator
    extends Translator<EventStateAction, EventStateBehavior> {
  EventStateTranslator({super.actionID});

  @override
  EventStateAction? reversedTranslate(
    String actionID,
    EventStateBehavior behavior,
  ) {
    if (behavior.infinity) {
      return null;
    }
    return EventStateAction(behavior.value);
  }

  @override
  EventStateBehavior translate(
    EventStateAction action,
    EventStateAction? minAction,
    EventStateAction? maxAction,
  ) {
    final sourcePriority =
        (action.getAttribute('')['sourcePriority']) as double?;
    return EventStateBehavior(
      action.value..sourcePriority = sourcePriority,
    );
  }
}
