import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/action/actions.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:quark/muabe_quark.dart';

class IntToDoubleTranslator extends Translator<IntAction, DoubleBehavior> {
  IntToDoubleTranslator({super.actionID});

  @override
  IntAction? reversedTranslate(String actionID, DoubleBehavior behavior) {
    if (behavior.infinity) {
      return null;
    }
    return IntAction(behavior.value.toInt());
  }

  @override
  DoubleBehavior translate(
    IntAction action,
    IntAction? minAction,
    IntAction? maxAction,
  ) {
    return DoubleBehavior(action.value.toDouble());
  }
}
