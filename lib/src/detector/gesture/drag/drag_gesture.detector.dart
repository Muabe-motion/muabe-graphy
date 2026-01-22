import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/gesture/drag/drag_gesture.detector.listener.dart';
import 'package:graphy/src/detector/types/types.dart';
import 'package:quark/muabe_quark.dart';

@DetectorReflectable()
class DragGestureDetector extends GestureDetectorType {
  final BuildContext context;

  final Offset _bufferCapacity = const Offset(20, 20);
  Offset _buffer = Offset.zero;
  Offset _prevOffset = Offset.zero;

  final Map<
      String,
      ActionPlugin? Function(
        ScaleUpdateDetails details,
      )> onUpadateListeners = {};

  final Map<
      String,
      ActionPlugin? Function(
        ScaleStartDetails details,
      )> onStartListeners = {};

  final Map<
      String,
      ActionPlugin? Function(
        ScaleEndDetails details,
      )> onEndListeners = {};

  DragGestureDetector(this.context);

  @override
  Type get recognizerType => ScaleGestureRecognizer;

  @override
  GestureRecognizerFactoryWithHandlers<GestureRecognizer> get recognizer =>
      GestureRecognizerFactoryWithHandlers<ScaleGestureRecognizer>(
        () => ScaleGestureRecognizer(),
        (instance) {
          instance.onUpdate = (details) {
            final List<ActionPlugin> actions = [];

            for (final listener in onUpadateListeners.values) {
              final action = listener(details);

              if (action != null) {
                actions.add(action);
              }
            }

            controller?.play(actions);

            _prevOffset = Offset(
              details.focalPoint.dx.floorToDouble(),
              details.focalPoint.dy.floorToDouble(),
            );
          };

          instance.onStart = (details) {
            final List<ActionPlugin> actions = [];

            _prevOffset = Offset(
              details.focalPoint.dx.floorToDouble(),
              details.focalPoint.dy.floorToDouble(),
            );

            for (final listener in onStartListeners.values) {
              final action = listener(details);
              if (action != null) {
                actions.add(action);
              }
            }

            controller?.play(actions);
          };

          instance.onEnd = (details) {
            _prevOffset = Offset.zero;

            final List<ActionPlugin> actions = [];

            for (final listener in onEndListeners.values) {
              final action = listener(details);
              if (action != null) {
                actions.add(action);
              }
            }

            controller?.play(actions);
          };
        },
      );

  @playerExport
  TouchStart get start => TouchStart(
        this,
        context: context,
      );

  @playerExport
  DragMove get move => DragMove(
        this,
        context: context,
      );

  @playerExport
  TouchEnd get end => TouchEnd(this);

  @playerExport
  Pinch get pinch => Pinch(this);
}

extension DragGestureDetectorUtils on DragGestureDetector {
  Offset? caculateDetla(ScaleUpdateDetails details) {
    ////////////////////////////////////////////////////
    ////////// 소수점 이하 미세한 움직임 무시 //////////
    ////////////////////////////////////////////////////

    final current = Offset(
      details.focalPoint.dx.floorToDouble(),
      details.focalPoint.dy.floorToDouble(),
    );

    if (current == _prevOffset) {
      return null;
    }

    final delta = current - _prevOffset;

    /////////////////////////////////
    ////////// buffer 기능 //////////
    /////////////////////////////////

    _buffer += delta;

    // x 좌표 버퍼 처리
    final (bufferX, actionDx) =
        _applyBuffer(_buffer.dx, _bufferCapacity.dx, delta.dx);

    if (bufferX != null) _buffer = Offset(bufferX, _buffer.dy);

    // y 좌표 버퍼 처리
    final (bufferY, actionDy) =
        _applyBuffer(_buffer.dy, _bufferCapacity.dy, delta.dy);

    if (bufferY != null) _buffer = Offset(_buffer.dx, bufferY);

    if (actionDx != 0 || actionDy != 0) {
      return Offset(
        actionDx,
        actionDy,
      );
    }

    return null;
  }

  (double? buffer, double value) _applyBuffer(
    double buffer,
    double capacity,
    double delta,
  ) {
    var value = 0.0;

    if (delta > 0) {
      if (buffer > capacity) {
        value = buffer - capacity;

        return (capacity, value);
      }
    } else if (delta < 0) {
      if (buffer < 0) {
        value = buffer;
        return (0, value);
      }
    }

    return (null, value);
  }
}
