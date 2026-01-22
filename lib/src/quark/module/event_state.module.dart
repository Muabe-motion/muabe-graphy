import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:graphy/src/quark/module_type/module_type.dart';
import 'package:quark/muabe_quark.dart';

class EventStateModule extends Module<EventStateBehavior> {
  final EventStateInfo? max;

  final ModuleType<EventStateBehavior>? moduleType;

  EventStateModule({
    this.max,
    this.moduleType,
  }) : super(
          moduleType ?? EventStateModuleType(),
          EventStateBehavior.infinity(),
          max == null ? EventStateBehavior.infinity() : EventStateBehavior(max),
        );
}
