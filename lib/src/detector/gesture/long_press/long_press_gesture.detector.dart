import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/gesture/long_press/long_press_gesture.detector.listener.dart';
import 'package:graphy/src/detector/types/types.dart';
import 'package:quark/muabe_quark.dart';

@DetectorReflectable()
class LongPressGestureDetector extends GestureDetectorType {
  @override
  Type get recognizerType => LongPressGestureRecognizer;

  final Map<String, ActionPlugin? Function(ScenarioController? controller)>
      onLongPressListeners = {};
  final Map<String, ActionPlugin? Function(ScenarioController? controller)>
      onLongPressUpListeners = {};

  @override
  GestureRecognizerFactoryWithHandlers<GestureRecognizer> get recognizer =>
      GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(
          () => LongPressGestureRecognizer(), (instance) {
        instance.onLongPressStart = (_) {
          final List<ActionPlugin> actions = [];

          for (final listener in onLongPressListeners.values) {
            final action = listener(controller);

            if (action != null) {
              actions.add(action);
            }
          }

          controller?.play(actions);
        };

        instance.onLongPressUp = () {
          final List<ActionPlugin> actions = [];

          for (final listener in onLongPressUpListeners.values) {
            final action = listener(controller);

            if (action != null) {
              actions.add(action);
            }
          }

          controller?.play(actions);
        };
      });

  @playerExport
  LongPress get longPress => LongPress(this);

  @playerExport
  LongPressEnd get end => LongPressEnd(this);
}
