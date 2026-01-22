import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/scene.model.dart';
import 'package:provider/provider.dart';

abstract class Collider extends StatelessWidget {
  ColliderShape get colliderShape;
}

/// 원형 콜라이더 위젯
class CircleCollider extends Collider {
  final CircleColliderShape shape;
  final Color color;
  final bool filled;

  CircleCollider({
    required this.shape,
    this.color = Colors.transparent,
    this.filled = false,
  });

  @override
  ColliderShape get colliderShape => shape;

  @override
  Widget build(BuildContext context) {
    final sceneModel = context.watch<SceneModel>();

    final correctedPosition = Offset(
      shape.localPosition.dx * sceneModel.scaleX,
      shape.localPosition.dy * sceneModel.scaleY,
    );

    final correctedRadius =
        shape.radius * (sceneModel.scaleX + sceneModel.scaleY) / 2;

    return CustomPaint(
      painter: _CirclePainter(
        center: correctedPosition, // Use localPosition as center for display
        radius: correctedRadius,
        color: color,
        filled: filled,
      ),
    );
  }
}

/// 직사각형 콜라이더 위젯
class RectangleCollider extends Collider {
  final RectangleColliderShape shape;
  final Color color;
  final bool filled;

  RectangleCollider({
    required this.shape,
    this.color = Colors.transparent,
    this.filled = false,
  });

  @override
  ColliderShape get colliderShape => shape;

  @override
  Widget build(BuildContext context) {
    final sceneModel = context.watch<SceneModel>();

    final correctedPosition = Offset(
      shape.localPosition.dx * sceneModel.scaleX,
      shape.localPosition.dy * sceneModel.scaleY,
    );

    final correctedSize = Size(
      shape.size.width * sceneModel.scaleX,
      shape.size.height * sceneModel.scaleY,
    );

    return CustomPaint(
      painter: _RectanglePainter(
        center: correctedPosition, // Use localPosition as center for display
        size: correctedSize,
        rotation: shape.rotation,
        color: color,
        filled: filled,
      ),
    );
  }
}

class _CirclePainter extends CustomPainter {
  final Offset center;
  final double radius;
  final Color color;
  final bool filled;

  _CirclePainter({
    required this.center,
    required this.radius,
    required this.color,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 2.0;

    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(_CirclePainter oldDelegate) =>
      center != oldDelegate.center ||
      radius != oldDelegate.radius ||
      color != oldDelegate.color ||
      filled != oldDelegate.filled;
}

class _RectanglePainter extends CustomPainter {
  final Offset center;
  final Size size;
  final double rotation;
  final Color color;
  final bool filled;

  _RectanglePainter({
    required this.center,
    required this.size,
    required this.rotation,
    required this.color,
    required this.filled,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
      ..strokeWidth = 2.0;

    // Calculate actual center point (center = localPosition + half size)
    final actualCenter = Offset(
      center.dx + this.size.width / 2,
      center.dy + this.size.height / 2,
    );

    if (rotation != 0) {
      canvas.save();
      // Rotate around actual center
      canvas.translate(actualCenter.dx, actualCenter.dy);
      canvas.rotate(rotation * math.pi / 180);
      canvas.translate(-actualCenter.dx, -actualCenter.dy);
    }

    final rect = Rect.fromLTWH(
      center.dx,
      center.dy,
      this.size.width,
      this.size.height,
    );

    canvas.drawRect(rect, paint);

    if (rotation != 0) {
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_RectanglePainter oldDelegate) =>
      center != oldDelegate.center ||
      size != oldDelegate.size ||
      rotation != oldDelegate.rotation ||
      color != oldDelegate.color ||
      filled != oldDelegate.filled;
}
