import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/action/actions.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:quark/muabe_quark.dart';

class DoubleTranslator extends Translator<DoubleAction, DoubleBehavior> {
  DoubleTranslator({super.actionID});

  @override
  DoubleAction? reversedTranslate(
    String actionID,
    DoubleBehavior behavior,
  ) {
    if (behavior.infinity) {
      return null;
    }
    return DoubleAction(behavior.value);
  }

  @override
  DoubleBehavior translate(
    DoubleAction action,
    DoubleAction? minAction,
    DoubleAction? maxAction,
  ) {
    return DoubleBehavior(action.value);
  }
}
