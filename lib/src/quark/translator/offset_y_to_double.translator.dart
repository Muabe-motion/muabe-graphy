import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/action/actions.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';
import 'package:quark/muabe_quark.dart';

/// TODO
/// 사실 Offset X, Y 분리 안하고 OffsetToOffset 해서 그냥 Offset 내보내고
/// 액션 단에서 Offset 분리해서 써도 되긴함...
/// 이건 형님과 논의 필요
class OffsetYToDoubleTranslator
    extends Translator<OffsetAction, DoubleBehavior> {
  OffsetYToDoubleTranslator({super.actionID});

  @override
  OffsetAction? reversedTranslate(String actionID, DoubleBehavior behavior) {
    if (behavior.infinity) {
      return null;
    }
    return OffsetAction(Offset(behavior.value, 0));
  }

  @override
  DoubleBehavior translate(
    OffsetAction action,
    OffsetAction? minAction,
    OffsetAction? maxAction,
  ) {
    return DoubleBehavior(action.value.dy);
  }
}
