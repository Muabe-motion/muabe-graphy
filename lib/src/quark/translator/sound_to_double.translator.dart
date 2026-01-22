import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:quark/muabe_quark.dart';

class SoundToDoubleTranslator
    extends Translator<SoundEventAction, DoubleBehavior> {
  SoundToDoubleTranslator({super.actionID});

  @override
  SoundEventAction? reversedTranslate(
      String actionID, DoubleBehavior behavior) {
    if (behavior.infinity) {
      return null;
    }

    return SoundEventAction(SoundEvent([], behavior.value));
  }

  @override
  DoubleBehavior translate(SoundEventAction action, SoundEventAction? minAction,
      SoundEventAction? maxAction) {
    return DoubleBehavior(action.value.decibel);
  }
}
