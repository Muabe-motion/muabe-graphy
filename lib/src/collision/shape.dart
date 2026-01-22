import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Base class for all collision shapes/colliders
abstract class ColliderShape {
  /// Local position relative to Actor's center
  final Offset localPosition;

  ColliderShape({required this.localPosition});

  /// Get the world space center position
  Offset getWorldCenter(Offset actorPosition) {
    return actorPosition + localPosition;
  }


  /// Get the bounding box of this collider (in world space)
  Rect getBoundingBox(Offset actorPosition);

  /// Check collision with another collider (both in world space)
  bool collidesWith(
    ColliderShape other,
    Offset actorPosition,
    Offset otherActorPosition,
  );
}

/// Circle collider with local position and radius
class CircleColliderShape extends ColliderShape {
  final double radius;

  CircleColliderShape({
    required super.localPosition,
    required this.radius,
  });


  @override
  Rect getBoundingBox(Offset actorPosition) {
    final worldCenter = getWorldCenter(actorPosition);
    return Rect.fromCircle(center: worldCenter, radius: radius);
  }

  @override
  bool collidesWith(
      ColliderShape other, Offset actorPosition, Offset otherActorPosition) {
    final worldCenter = getWorldCenter(actorPosition);

    if (other is CircleColliderShape) {
      final otherWorldCenter = other.getWorldCenter(otherActorPosition);
      final distance = (worldCenter - otherWorldCenter).distance;
      return distance < radius + other.radius;
    } else if (other is RectangleColliderShape) {
      return other.collidesWith(this, otherActorPosition, actorPosition);
    }

    return false;
  }
}

/// Rectangle collider with local position, size, and rotation
class RectangleColliderShape extends ColliderShape {
  final Size size;
  /// Rotation angle in degrees (0-360)
  final double rotation;

  RectangleColliderShape({
    required super.localPosition,
    required this.size,
    this.rotation = 0,
  });

  @override
  Offset getWorldCenter(Offset actorPosition) {
    final leftTop = actorPosition + localPosition;
    return leftTop + Offset(size.width / 2, size.height / 2);
  }


  @override
  Rect getBoundingBox(Offset actorPosition) {
    final leftTop = actorPosition + localPosition;

    if (rotation == 0) {
      return Rect.fromLTWH(
        leftTop.dx,
        leftTop.dy,
        size.width,
        size.height,
      );
    }

    // For rotated rectangles, calculate actual center and use existing rotation logic
    final worldCenter = getWorldCenter(actorPosition);

    // Calculate rotated corners
    final halfW = size.width / 2;
    final halfH = size.height / 2;
    final corners = [
      Offset(-halfW, -halfH),
      Offset(halfW, -halfH),
      Offset(halfW, halfH),
      Offset(-halfW, halfH),
    ];

    final radians = rotation * math.pi / 180;
    final cosR = math.cos(radians);
    final sinR = math.sin(radians);

    double minX = double.infinity;
    double maxX = double.negativeInfinity;
    double minY = double.infinity;
    double maxY = double.negativeInfinity;

    for (final corner in corners) {
      final rotatedX = corner.dx * cosR - corner.dy * sinR + worldCenter.dx;
      final rotatedY = corner.dx * sinR + corner.dy * cosR + worldCenter.dy;

      minX = math.min(minX, rotatedX);
      maxX = math.max(maxX, rotatedX);
      minY = math.min(minY, rotatedY);
      maxY = math.max(maxY, rotatedY);
    }

    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }

  @override
  bool collidesWith(
      ColliderShape other, Offset actorPosition, Offset otherActorPosition) {
    if (other is RectangleColliderShape) {
      return _rectangleVsRectangle(
          this, other, actorPosition, otherActorPosition);
    } else if (other is CircleColliderShape) {
      return _rectangleVsCircle(this, other, actorPosition, otherActorPosition);
    }

    return false;
  }

  static bool _rectangleVsRectangle(
    RectangleColliderShape r1,
    RectangleColliderShape r2,
    Offset actor1Pos,
    Offset actor2Pos,
  ) {
    // Simple AABB check if both are not rotated
    if (r1.rotation == 0 && r2.rotation == 0) {
      final box1 = r1.getBoundingBox(actor1Pos);
      final box2 = r2.getBoundingBox(actor2Pos);
      return box1.overlaps(box2);
    }

    // SAT (Separating Axis Theorem) for rotated rectangles
    return _satRectangleCollision(r1, r2, actor1Pos, actor2Pos);
  }

  /// SAT collision detection for rotated rectangles
  static bool _satRectangleCollision(
    RectangleColliderShape r1,
    RectangleColliderShape r2,
    Offset actor1Pos,
    Offset actor2Pos,
  ) {
    final center1 = r1.getWorldCenter(actor1Pos);
    final center2 = r2.getWorldCenter(actor2Pos);

    // Get corners for both rectangles
    final corners1 = _getRotatedCorners(r1, center1);
    final corners2 = _getRotatedCorners(r2, center2);

    // Test axes from r1 (2 axes: perpendicular edges)
    final axes1 = _getRectangleAxes(r1.rotation);
    for (final axis in axes1) {
      if (!_overlapOnAxis(corners1, corners2, axis)) {
        return false; // Separating axis found
      }
    }

    // Test axes from r2 (2 axes: perpendicular edges)
    final axes2 = _getRectangleAxes(r2.rotation);
    for (final axis in axes2) {
      if (!_overlapOnAxis(corners1, corners2, axis)) {
        return false; // Separating axis found
      }
    }

    return true; // No separating axis found = collision
  }

  /// Get the 4 corners of a rotated rectangle
  static List<Offset> _getRotatedCorners(
      RectangleColliderShape rect, Offset center) {
    final halfW = rect.size.width / 2;
    final halfH = rect.size.height / 2;

    final radians = rect.rotation * math.pi / 180;
    final cosR = math.cos(radians);
    final sinR = math.sin(radians);

    final corners = [
      Offset(-halfW, -halfH),
      Offset(halfW, -halfH),
      Offset(halfW, halfH),
      Offset(-halfW, halfH),
    ];

    return corners.map((corner) {
      final rotatedX = corner.dx * cosR - corner.dy * sinR + center.dx;
      final rotatedY = corner.dx * sinR + corner.dy * cosR + center.dy;
      return Offset(rotatedX, rotatedY);
    }).toList();
  }

  /// Get the 2 perpendicular axes for a rectangle (based on its rotation)
  static List<Offset> _getRectangleAxes(double rotation) {
    final radians = rotation * math.pi / 180;
    final cosR = math.cos(radians);
    final sinR = math.sin(radians);

    return [
      Offset(cosR, sinR), // First edge direction
      Offset(-sinR, cosR), // Perpendicular direction
    ];
  }

  /// Project corners onto an axis and check for overlap
  static bool _overlapOnAxis(
      List<Offset> corners1, List<Offset> corners2, Offset axis) {
    double min1 = double.infinity;
    double max1 = double.negativeInfinity;
    double min2 = double.infinity;
    double max2 = double.negativeInfinity;

    // Project corners1 onto axis
    for (final corner in corners1) {
      final projection = corner.dx * axis.dx + corner.dy * axis.dy;
      min1 = math.min(min1, projection);
      max1 = math.max(max1, projection);
    }

    // Project corners2 onto axis
    for (final corner in corners2) {
      final projection = corner.dx * axis.dx + corner.dy * axis.dy;
      min2 = math.min(min2, projection);
      max2 = math.max(max2, projection);
    }

    // Check for overlap
    return !(max1 < min2 || max2 < min1);
  }


  static bool _rectangleVsCircle(
    RectangleColliderShape rect,
    CircleColliderShape circle,
    Offset rectActorPos,
    Offset circleActorPos,
  ) {
    final rectCenter = rect.getWorldCenter(rectActorPos);
    final circleCenter = circle.getWorldCenter(circleActorPos);

    if (rect.rotation == 0) {
      // No rotation: use simple AABB approach
      final closestX = math.max(
        rectCenter.dx - rect.size.width / 2,
        math.min(circleCenter.dx, rectCenter.dx + rect.size.width / 2),
      );
      final closestY = math.max(
        rectCenter.dy - rect.size.height / 2,
        math.min(circleCenter.dy, rectCenter.dy + rect.size.height / 2),
      );

      final distance = (circleCenter - Offset(closestX, closestY)).distance;
      return distance < circle.radius;
    }

    // Rotated rectangle: transform circle center to rectangle's local space
    final radians = rect.rotation * math.pi / 180;
    final cosR = math.cos(radians);
    final sinR = math.sin(radians);

    // Translate circle center to rect's origin
    final translated = circleCenter - rectCenter;

    // Inverse rotate to align with rectangle's local axes
    final localX = translated.dx * cosR + translated.dy * sinR;
    final localY = -translated.dx * sinR + translated.dy * cosR;

    // Find closest point in local space (AABB)
    final halfW = rect.size.width / 2;
    final halfH = rect.size.height / 2;
    final closestLocalX = math.max(-halfW, math.min(localX, halfW));
    final closestLocalY = math.max(-halfH, math.min(localY, halfH));

    // Distance from circle center to closest point
    final dx = localX - closestLocalX;
    final dy = localY - closestLocalY;
    final distance = math.sqrt(dx * dx + dy * dy);

    return distance < circle.radius;
  }
}
