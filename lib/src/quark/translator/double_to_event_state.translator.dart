import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:quark/muabe_quark.dart';

class DoubleToEventStateTranslator
    extends Translator<DoubleAction, EventStateBehavior> {
  final double maxSize;
  double value = 0.0;

  DoubleToEventStateTranslator({
    super.actionID,
    required this.maxSize,
  });

  @override
  DoubleAction? reversedTranslate(
    String actionID,
    EventStateBehavior behavior,
  ) {
    if (behavior.infinity) {
      return null;
    }
    return DoubleAction(0);
  }

  @override
  EventStateBehavior translate(
    DoubleAction action,
    DoubleAction? minAction,
    DoubleAction? maxAction,
  ) {
    /// TODO
    ///
    /// double을 EventState로 변경하려다 보니 tally를 아래와 같이 사용함.
    /// 원래 tally는 누적된 값이 Player까지 전달되서 player에서 사용하는건데
    /// 아래처럼 Translator에서 사용해도 되나??
    ///
    /// 근데 Translator에서는 누적값을 못받는것 같아,,,, 이렇게 안하면 어떻게해??
    if (action.tally) {
      value += action.value;
    } else {
      value = action.value;
    }

    return EventStateBehavior(
      value < maxSize
          ? EventStateInfo(state: EventState.start)
          : EventStateInfo(state: EventState.end),
    );
  }
}
