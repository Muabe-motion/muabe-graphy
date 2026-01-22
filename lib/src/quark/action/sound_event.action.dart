// ignore_for_file: override_on_non_overriding_member

import 'package:graphy/graphy.dart';
import 'package:quark/core/combination.dart';
import 'package:quark/core/management/consume_controller.dart';

class SoundEventAction extends ActionPlugin<SoundEvent> {
  SoundEventAction(
    super.value, {
    super.actionID,
  });

  @override
  Comparison compare(ActionPlugin<SoundEvent> action) => Comparison(
        value == action.value,
        value.decibel > action.value.decibel,
        value.decibel < action.value.decibel,
      );

  @override
  SoundEventAction minus(ActionPlugin<SoundEvent> action) {
    return SoundEventAction(
        SoundEvent([], value.decibel - action.value.decibel));
  }

  @override
  SoundEventAction plus(ActionPlugin<SoundEvent> action) {
    return SoundEventAction(
        SoundEvent([], value.decibel + action.value.decibel));
  }
}
