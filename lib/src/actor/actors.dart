import 'package:reflectable/reflectable.dart';

export './actor_demo.dart';
export 'actor.dart';
export 'actors.reflectable.dart';
export 'multi.actor.dart';

class ActorReflectable extends Reflectable {
  const ActorReflectable()
      : super(newInstanceCapability, declarationsCapability);
}

const actorReflectable = ActorReflectable();

void main(List<String> args) {}
