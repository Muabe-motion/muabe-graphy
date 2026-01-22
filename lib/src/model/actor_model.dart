import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class ActorModel extends ChangeNotifier {
  final ScenarioController controller;
  final Offset initialPosition;
  final TickerProviderStateMixin tickerProvider;
  final String actorName;
  final ColliderShape? collider;
  AnimationController? _animationController;
  bool isVisibleByOrder = false;
  bool isChildTransparent = false;

  List<VoidCallback> gifControllerListeners = [];
  double? gifControllerPrevPosition;

  late Offset currentPosition;
  double xDegree = 0.0;
  double yDegree = 0.0;
  double zDegree = 0.0;

  double scale = 0.0;
  bool isScenarioDone = false;

  ActorModel({
    required this.controller,
    required this.initialPosition,
    required this.tickerProvider,
    required this.actorName,
    this.collider,
  }) {
    currentPosition = initialPosition;
  }

  AnimationController createAnimationController() {
    final animationController = AnimationController(vsync: tickerProvider);

    _animationController = animationController;

    return animationController;
  }

  void setChildTransparency(bool isTransparent) {
    isChildTransparent = isTransparent;
    notifyListeners();
  }

  @override
  void dispose() {
    _animationController?.dispose();
    gifControllerListeners.clear();
    gifControllerPrevPosition = null;

    super.dispose();
  }

  void setXDegree(double newDegree) {
    if (xDegree != newDegree) {
      xDegree = newDegree;
      notifyListeners();
    }
  }

  void setYDegree(double newDegree) {
    if (yDegree != newDegree) {
      yDegree = newDegree;
      notifyListeners();
    }
  }

  void setZDegree(double newDegree) {
    if (zDegree != newDegree) {
      zDegree = newDegree;
      notifyListeners();
    }
  }

  void setScale(double newScale) {
    if (scale != newScale) {
      scale = newScale;
      notifyListeners();
    }
  }

  void changePosition(Offset newPos) {
    currentPosition = newPos;

    controller.sceneModel.collisionSystem.onActorMoved(this);
    notifyListeners();
  }

  void setScenarioState(bool isDone) {
    if (isScenarioDone != isDone) {
      isScenarioDone = isDone;
      notifyListeners();
    }
  }

  void enterToScene() {
    isVisibleByOrder = true;

    notifyListeners();
  }

  void exitFromScene() {
    isVisibleByOrder = false;

    notifyListeners();
  }
}
