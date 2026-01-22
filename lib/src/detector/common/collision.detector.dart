import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/model/models.dart';
import 'package:graphy/src/quark/translator/translators.dart';
import 'package:quark/muabe_quark.dart';

@DetectorReflectable()
class CollisionDetector extends Detector {
  final Map<String, ActionPlugin? Function(String actorName)>
      _onCollisionEnter = {};
  final Map<String, ActionPlugin? Function(String actorName)> _onCollisionExit =
      {};

  var _actionID = 'Collision::Detector';

  @override
  void init(ScenarioController controller) {
    super.controller = controller;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.sceneModel.collisionSystem
              .onCollisionEnter[controller.actorModel.actorName] =
          (ActorModel actor) {
        final List<ActionPlugin> actions = [];

        for (final listener in _onCollisionEnter.values) {
          final action = listener(actor.actorName);

          if (action != null) {
            actions.add(action);
          }
        }

        controller.play(actions);
      };

      controller.sceneModel.collisionSystem
              .onCollisionExit[controller.actorModel.actorName] =
          (ActorModel actor) {
        final List<ActionPlugin> actions = [];

        for (final listener in _onCollisionExit.values) {
          final action = listener(actor.actorName);

          if (action != null) {
            actions.add(action);
          }
        }

        controller.play(actions);
      };
    });
  }

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'opponents': List<String>,
    },
  )
  RawSign<Detector, EventStateInfo> enter({
    String id = '',
    required List<String> opponents,
  }) {
    _actionID = id.isNotEmpty ? id : _actionID;

    _onCollisionEnter.putIfAbsent(
      _actionID,
      () => (String colliderName) {
        if (opponents.contains(colliderName)) {
          print(
            '충돌 발생 ::: ${controller?.actorModel.actorName} <-> $colliderName',
          );

          return EventStateAction(
            EventStateInfo(state: EventState.start),
            actionID: _actionID,
          );
        }

        return null;
      },
    );

    return RawSign(
      detector: this,
      actionID: _actionID,
    )..translator = EventStateTranslator(
        actionID: _actionID,
      );
  }

  @PlayerExport(
    returnType: EventStateInfo,
    parameterTypes: {
      'id': String,
      'opponents': List<String>,
    },
  )
  RawSign<Detector, EventStateInfo> exit({
    String id = '',
    required List<String> opponents,
  }) {
    _actionID = id.isNotEmpty ? id : _actionID;

    _onCollisionExit.putIfAbsent(
      _actionID,
      () => (String colliderName) {
        if (opponents.contains(colliderName)) {
          print(
            '충돌 종료 ::: $colliderName',
          );
          return EventStateAction(
            EventStateInfo(state: EventState.end),
            actionID: _actionID,
          );
        }

        return null;
      },
    );

    return RawSign(
      detector: this,
      actionID: _actionID,
    )..translator = EventStateTranslator(
        actionID: _actionID,
      );
  }
}
