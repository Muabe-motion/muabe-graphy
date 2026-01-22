import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/gesture/tap/tap_gesture.detector.listener.dart';
import 'package:graphy/src/detector/types/gesture.detector_type.dart';
import 'package:quark/core/combination.dart';

@DetectorReflectable()
class TapGestureDetector extends GestureDetectorType {
  final Map<String, ActionPlugin? Function()> onTapListeners = {};
  final Map<String, ActionPlugin? Function(TapUpDetails details)>
      onTapUpListeners = {};

  @override
  GestureRecognizerFactoryWithHandlers<GestureRecognizer> get recognizer =>
      GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(
        () => TapGestureRecognizer(),
        (instance) {
          instance.onTap = () {
            final List<ActionPlugin> actions = [];

            for (final listener in onTapListeners.values) {
              final action = listener();

              if (action != null) {
                actions.add(action);
              }
            }

            controller?.play(actions);
          };

          instance.onTapUp = (details) {
            final List<ActionPlugin> actions = [];

            for (final listener in onTapUpListeners.values) {
              final action = listener(details);

              if (action != null) {
                actions.add(action);
              }
            }

            controller?.play(actions);
          };
        },
      );

  @override
  Type get recognizerType => TapGestureRecognizer;

  @playerExport
  Tap get tap => Tap(this);

  @playerExport
  TapUp get tapUp => TapUp(this);
}
