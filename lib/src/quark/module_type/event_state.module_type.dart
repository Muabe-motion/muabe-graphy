import 'package:graphy/src/quark/behavior/behavior.dart';

import 'package:quark/muabe_quark.dart';

class EventStateModuleType extends ModuleType<EventStateBehavior> {
  EventStateModuleType() : super();

  @override
  double priority(
    EventStateBehavior minBehavior,
    EventStateBehavior maxBehavior,
    EventStateBehavior currentBehavior,
  ) {
    return currentBehavior.value == maxBehavior.value ? 1 : 0.5;
    // if (currentBehavior.value == EventState.end) return 1;
    // return currentBehavior.value.index / EventState.values.length;
  }

  /// TODO 이거 뭔지 찾아봐야함
  @override
  EventStateBehavior behavior(
    double priority,
    EventStateBehavior minBehavior,
    EventStateBehavior maxBehavior,
  ) {
    // TODO: implement behavior
    throw UnimplementedError();
  }
}
