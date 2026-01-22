import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:quark/core/module.dart';

class DeltaRightToEventStateTranslator
    extends Translator<OffsetAction, EventStateBehavior> {
  var _offset = Offset.zero;

  DeltaRightToEventStateTranslator({
    super.actionID,
  });

  @override
  OffsetAction? reversedTranslate(
    String actionID,
    EventStateBehavior behavior,
  ) {
    if (behavior.infinity) {
      return null;
    }
    return OffsetAction(_offset);
  }

  @override
  EventStateBehavior? translate(
    OffsetAction action,
    OffsetAction? minAction,
    OffsetAction? maxAction,
  ) {
    _offset = action.value;

    if (action.value.dx > 0) {
      return EventStateBehavior(EventStateInfo(state: EventState.start));
    } else if (action.value.dx < 0) {
      return EventStateBehavior(EventStateInfo(state: EventState.end));
    }

    return null;
  }
}

class DeltaLeftToEventStateTranslator
    extends Translator<OffsetAction, EventStateBehavior> {
  var _offset = Offset.zero;

  DeltaLeftToEventStateTranslator({
    super.actionID,
  });

  @override
  OffsetAction? reversedTranslate(
    String actionID,
    EventStateBehavior behavior,
  ) {
    if (behavior.infinity) {
      return null;
    }
    return OffsetAction(_offset);
  }

  @override
  EventStateBehavior? translate(
    OffsetAction action,
    OffsetAction? minAction,
    OffsetAction? maxAction,
  ) {
    _offset = action.value;

    if (action.value.dx < 0) {
      return EventStateBehavior(EventStateInfo(state: EventState.start));
    } else if (action.value.dx > 0) {
      return EventStateBehavior(EventStateInfo(state: EventState.end));
    }

    return null;
  }
}
