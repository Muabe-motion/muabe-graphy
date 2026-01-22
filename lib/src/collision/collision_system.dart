import 'package:flutter/material.dart';
import 'package:graphy/src/actor/actor_info.dart';
import 'package:graphy/src/model/models.dart';

class CollisionSystem {
  final Map<String, ActorInfo> _actorInfos;
  final Map<String, Function(ActorModel)> onCollisionEnter = {};
  final Map<String, Function(ActorModel)> onCollisionExit = {};

  final Map<String, Set<ActorModel>> _currentCollisions = {};
  final Map<String, Set<ActorModel>> _previousCollisions = {};

  final Map<String, ActorModel> _dirtyActors = {};

  bool _collisionCheckScheduled = false;

  CollisionSystem({required Map<String, ActorInfo> actorInfos})
      : _actorInfos = actorInfos;

  void _markDirty(ActorModel actor) {
    _dirtyActors[actor.actorName] = actor;
  }

  void onActorMoved(ActorModel actor) {
    _markDirty(actor);

    if (!_collisionCheckScheduled) {
      _collisionCheckScheduled = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _processAllCollisions();
        _collisionCheckScheduled = false;
      });
    }
  }

  void _registerActor(String actorName) {
    _currentCollisions[actorName] ??= {};
    _previousCollisions[actorName] ??= {};
  }

  void _processAllCollisions() {
    // 이전 충돌 내용 백업
    _previousCollisions.clear();
    _currentCollisions.forEach((key, value) {
      _previousCollisions[key] = Set.from(value);
    });

    // 현재 충돌 내용 초기화
    for (final key in _currentCollisions.keys) {
      _currentCollisions[key]?.clear();
    }

    for (final dirtyActor in _dirtyActors.values) {
      final dirtyName = dirtyActor.actorName;

      // 이전에 충돌했던 Actor들 추적 (Exit 감지용)
      final previouslyColliding =
          Set<ActorModel>.from(_previousCollisions[dirtyName] ?? {});
      _registerActor(dirtyName);

      for (final actorInfo in _actorInfos.values) {
        final otherActor = actorInfo.model;
        if (otherActor.actorName == dirtyActor.actorName) continue;

        if (_checkCollision(dirtyActor, otherActor)) {
          // 현재 충돌 중
          _currentCollisions[dirtyActor.actorName]?.add(otherActor);
          _currentCollisions[otherActor.actorName]?.add(dirtyActor);

          previouslyColliding.remove(otherActor);

          final wasColliding =
              _previousCollisions[dirtyActor.actorName]?.contains(otherActor) ??
                  false;

          if (!wasColliding) {
            // 새로운 충돌
            onCollisionEnter[otherActor.actorName]?.call(dirtyActor);
            onCollisionEnter[dirtyActor.actorName]?.call(otherActor);
          } else {
            // 충돌 유지
            // print('충돌 유지!!');
          }
        }
      }

      for (final exitedActorModel in previouslyColliding) {
        final exitedActorInfo = _actorInfos[exitedActorModel.actorName];

        if (exitedActorInfo != null) {
          final exitedActor = exitedActorInfo.model;
          onCollisionExit[exitedActor.actorName]?.call(dirtyActor);
          onCollisionExit[dirtyActor.actorName]?.call(exitedActor);
        }
      }
    }

    _dirtyActors.clear();
  }

  /// Collider 기반 충돌 감지
  ///
  /// 현재 구현: 단일 Collider 지원
  /// - Actor당 하나의 Collider만 지원
  /// - 1:1 충돌 감지로 간단하고 성능 우수
  ///
  /// ========================================
  /// 다중 Collider 지원 계획 (향후 구현)
  /// ========================================
  ///
  /// ## 구조 변경 방안
  /// ```dart
  /// // Actor.dart
  /// final List<Widget>? colliders; // 복수 colliders
  ///
  /// // ActorModel.dart
  /// final List<ColliderShape>? colliders; // 복수 colliders
  ///
  /// // 시각적 표시 (Actor Stack)
  /// Stack(children: [...?widget.colliders]) // 여러 collider spread
  /// ```
  ///
  /// ## 충돌 감지 구현 방안
  ///
  /// ### 방안 A: 전체 조합 검사 (정확성 우선)
  /// ```dart
  /// bool _checkCollision(ActorModel actor1, ActorModel actor2) {
  ///   final colliders1 = actor1.colliders ?? [];
  ///   final colliders2 = actor2.colliders ?? [];
  ///
  ///   // 모든 조합을 검사 (N×M)
  ///   for (final c1 in colliders1) {
  ///     for (final c2 in colliders2) {
  ///       if (c1.collidesWith(c2, pos1, pos2)) return true;
  ///     }
  ///   }
  ///   return false;
  /// }
  /// ```
  /// 장점: 정확한 충돌 감지
  /// 단점: 성능 부담 (O(N×M))
  ///
  /// ### 방안 B: Bounding Box 최적화 (성능 + 정확성)
  /// ```dart
  /// bool _checkCollision(ActorModel actor1, ActorModel actor2) {
  ///   // 1단계: 전체 Bounding Box 사전 검사 (빠른 거절)
  ///   final bbox1 = _getCombinedBoundingBox(colliders1, pos1);
  ///   final bbox2 = _getCombinedBoundingBox(colliders2, pos2);
  ///   if (!bbox1.overlaps(bbox2)) return false;
  ///
  ///   // 2단계: 세밀한 충돌 검사 (필요시에만)
  ///   return _checkDetailedCollision(colliders1, colliders2);
  /// }
  /// ```
  /// 장점: 대부분의 경우 빠름, 정확함
  /// 단점: 구현 복잡성 증가
  ///
  /// ### 방안 C: 세밀한 충돌 정보 제공 (고급 기능)
  /// ```dart
  /// CollisionResult _checkCollisionDetailed(...) {
  ///   return CollisionResult(
  ///     isColliding: true,
  ///     collidingPairs: [
  ///       CollisionPair(collider1: head, collider2: obstacle, ...),
  ///       CollisionPair(collider1: body, collider2: ground, ...),
  ///     ]
  ///   );
  /// }
  /// ```
  /// 장점: 어떤 collider들이 충돌했는지 상세 정보
  /// 단점: API 복잡성, 메모리 사용량 증가
  ///
  /// ## 단계적 구현 전략
  /// 1단계: 방안 A (기본 다중 지원) - 기능 검증
  /// 2단계: 방안 B (성능 최적화) - Bounding Box 사전 검사
  /// 3단계: 방안 C (고급 기능) - 세밀한 충돌 정보 제공
  ///
  /// ## 사용 사례
  /// - 복잡한 캐릭터: 머리, 몸통, 팔, 다리 각각 다른 collider
  /// - 차량: 바퀴, 차체, 범퍼 등 부위별 충돌 감지
  /// - 지형: 여러 충돌 영역을 가진 복잡한 오브젝트
  ///
  /// ## 성능 고려사항
  /// - Actor 수: N, 평균 Collider 수: C일 때
  /// - 현재: O(N²) 비교
  /// - 다중 후: O(N² × C²) 비교 (최악의 경우)
  /// - Bounding Box 최적화로 실제로는 훨씬 적은 연산
  ///
  bool _checkCollision(
    ActorModel dirtyActor,
    ActorModel otherActor,
  ) {
    // 둘 다 콜라이더가 있어야 충돌 감지 가능
    final collider1 = dirtyActor.collider;
    final collider2 = otherActor.collider;

    if (collider1 == null || collider2 == null) {
      return false;
    }

    // Collider끼리 충돌 감지 (월드 좌표계에서)
    return collider1.collidesWith(
      collider2,
      dirtyActor.currentPosition,
      otherActor.currentPosition,
    );
  }
}
