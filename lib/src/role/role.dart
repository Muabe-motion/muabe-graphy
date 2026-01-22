// ignore_for_file: use_setters_to_change_properties

import 'package:flutter/material.dart';
import 'package:graphy/src/model/actor_model.dart';
import 'package:quark/muabe_quark.dart';

abstract class Role<B extends Behavior, Data> extends PlayerPlugin<B, Data> {
  final Transformation<B, Data>? transformation;
  late final ActorModel actor;

  Role({this.transformation}) : super(transformation ?? SimplePlayTransform());

  void initialize(ActorModel actor) {
    this.actor = actor;
  }

  void role(Data value);

  @override
  void play(Data data, B min, B max) {
    this.role(data);
  }

  Quark? _connectedQuark;

  /// PlayVideo Role에서 사용되는 listener를 중앙에서 관리.
  /// Role은 항상 instance를 생성하면서 사용되는데, 자동재생 되는 player가 있는 경우(EventState,Int)
  ///
  /// 각각 listener를 사용하게 되면 다른 PlayVideo Role 이 실행됐을때,
  /// listener를 삭제할 수 없어 listener가 계속 동작하게 됨.
  static final List<VoidCallback> _listeners = [];
  static void addListener(VoidCallback callback) {
    _listeners.add(callback);
  }

  static void removeAllListeners(void Function(VoidCallback) removeListener) {
    for (final listener in _listeners) {
      removeListener.call(listener);
    }
    _listeners.clear();
  }

  set quark(Quark? quark) => _connectedQuark = quark;
  double? get connectedPriority => _connectedQuark?.combination.priority;
}

/// 내부에서 ainmation을 사용하는 경우, 동일한 value가 전달 됐을때
/// 불필요한 animation 객체를 생성하지 않기 위해 value 중복처리가 되어 있는 클래스
abstract class AnimationRole<B extends Behavior, Data, A>
    extends Role<B, Data> {
  Duration? duration;

  AnimationRole({
    super.transformation,
    this.duration,
  }) {
    duration ??= const Duration(milliseconds: 500);
  }

  Data? _prevData;
  late Animation<A> _animation;
  late AnimationController animationController;

  Animation<A> animation();
  Function() listener(Animation<A> animation);

  @override
  void play(Data data, B min, B max) {
    if (_prevData != null && _prevData == data) {
      return;
    }

    _prevData = data;

    super.play(data, min, max);
  }

  @override
  void initialize(ActorModel actor) {
    super.initialize(actor);

    animationController = actor.createAnimationController();
    animationController.duration = duration;

    _animation = animation();
    _animation.addListener(listener(_animation));
  }
}
