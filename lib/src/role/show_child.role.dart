import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

@RoleReflectable()
class ShowChild extends Role<EventStateBehavior, EventStateInfo> {
  final EventState state;

  ShowChild({
    required this.state,
  });

  @override
  void role(EventStateInfo value) {
    if (value.state == state) {
      actor.setChildTransparency(false);
    }
  }
}
