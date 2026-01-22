import 'dart:async';

import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/scene.model.dart';

abstract class EventStreamManager<T> {
  late SceneModel sceneModel;

  void initialize(ScenarioController controller) {
    sceneModel = controller.sceneModel;
  }

  void addCallback(
    Type owner,
    String controllerHashCode,
    Function(T event) callback,
  ) {
    sceneModel.sceneStreamManager.addCallback(
      owner,
      controllerHashCode,
      callback,
    );
  }

  /// Scenario generator에서 Scenario가 생성될 때 실행되는 메소드
  void startStream(Type owner) {
    sceneModel.sceneStreamManager.addSubscription(owner, stream);
  }

  Stream<T> get stream;
}
