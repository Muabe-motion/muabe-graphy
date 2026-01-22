// ignore_for_file: avoid_dynamic_calls

import 'dart:async';

/// Detector에 사용되는 Event Stream의 타입을 key로 subscription과 callback을 저장 및 관리
/// ex) AccelerometerEventStream
class SceneStreamManager {
  final Map<Type, StreamSubscription> _subscriptions = {};
  final Map<Type, Map<String, Function>> _callbacks = {};

  void addSubscription(Type owner, Stream stream) {
    _subscriptions.putIfAbsent(
      owner,
      () => stream.listen(
        (event) {
          _callbacks[owner]?.entries.forEach(
                (controllers) => controllers.value.call(event),
              );
        },
      ),
    );
  }

  void addCallback(Type owner, String controllerHashCode, Function callback) {
    _callbacks.putIfAbsent(
      owner,
      () => {},
    );

    _callbacks[owner]!.putIfAbsent(controllerHashCode, () => callback);
  }

  void dispose() {
    _subscriptions.forEach((_, subscription) {
      subscription.cancel();
    });
  }
}
