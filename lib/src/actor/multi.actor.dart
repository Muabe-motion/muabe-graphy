import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/models.dart';
import 'package:provider/provider.dart';
import 'package:quark/core/combiner/and.dart' as combiner;
import 'package:quark/core/quark.dart';

@ActorReflectable()
class MultiActor extends StatefulWidget {
  final List<Actor> actors;
  final bool allowInitialActing;
  final bool allowInitialVisibility;
  final bool allowContinueActing;
  final bool allowContinueVisibility;
  final String doneOption;
  final ScenarioController scenario;

  MultiActor({
    super.key,
    required this.actors,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.doneOption = And.ALL_DONE,
  }) : scenario = _EmptyController();

  @override
  State<MultiActor> createState() => _MultiActorState();
}

class _MultiActorState extends State<MultiActor> with TickerProviderStateMixin {
  bool visibleState = false;
  late final ValueNotifier<bool> parentVisibleNotifier;

  @override
  void initState() {
    super.initState();
    parentVisibleNotifier = ValueNotifier(visibleState);
  }

  @override
  void dispose() {
    parentVisibleNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext _) {
    final sceneModel = context.watch<SceneModel>();

    return ChangeNotifierProvider(
      create: (context) {
        final actorModel = ActorModel(
          controller: widget.scenario,
          initialPosition: Offset.zero,
          tickerProvider: this,
          actorName: 'MULTI-ACTOR',
        );

        /// 순서가 있는 Scene의 경우 순서대로 actor를 꺼내기 위해
        /// LinkedHashMap에 actor push
        sceneModel.addActor(actorModel);

        return actorModel;
      },
      builder: (context, _) {
        final actorModel = context.watch<ActorModel>();

        if (widget.scenario.needInitialized) {
          /// 자식 actor -> ScenarioController의 초기화 이후에 합성 로직을 실행하기 위해
          /// addPostFrameCallback 사용
          WidgetsBinding.instance.addPostFrameCallback(
            (_) {
              final combination = Combine.and(
                widget.actors
                    .map(
                      (actor) => actor.scenario.scenario,
                    )
                    .toList(),
                doneOption: widget.doneOption,
              );

              combination.eventManager.addStateEvent(
                ActorScenarioStateEvent(
                  actorContext: context,
                  allowContinueActing: widget.allowContinueActing,
                ),
              );

              final quark = Quark(combination);

              for (final actor in widget.actors) {
                actor.scenario.multiActorQuark = quark;
              }

              widget.scenario.initialize(
                context,
                null,
              );
            },
          );
        }
        setVisibleState(actorModel);

        /// Visibility => Opacity로 변경
        /// MultiActor가 VideoScene.actors(Combine.next)에 들어갈 때 문제 상황 발생
        /// VideoScene가 랜더링 될 때 자식 actor들의 scenario들이 initialize 되면서 scenario가 등록이 되어야함.
        /// 그래야 전체 VideoScene에 대한 트리가 정상적으로 만들어지니까!
        ///
        /// 그런데 Visibility로 하위 Actor를 감싼 MultiActor가 중간에 들어가게 되면,
        /// MultiActor가 아직 visibleState = false 상태이때문에, MultiActor 자신은 빌더의 로직이 실행되지만
        /// 하위 자식 actor들이 랜더링 되지 않아 scenario가 등록되지 않는 버그가 발생.
        ///
        /// 그 결과, VideoScene의 시나리오에 MultiActor의 자식 actor 시나리오가 등록되지 않아 결국
        /// 의도 하지 않게 동작함.
        /// 예를들어, 1번 일반 Actor - 2번 MultiActor, Combine.next로 VideoScene에 집어넣으면 next 트리에 1번 Actor만 등록됨.
        /// 그러면 next의 자체 버그에 의해(자식 노드 하나일때는 실행이 안되는 버그) 트리 자체가 아예 동작을 안함.
        ///
        /// 이걸 해결하기 위해 Opacity로 변경
        return Opacity(
          opacity: visibleState ? 1 : 0,
          child: MultiActorInheritedNotifier(
            notifier: parentVisibleNotifier,
            child: Stack(
              children: [...widget.actors],
            ),
          ),
        );
      },
    );
  }

  void setVisibleState(ActorModel actorModel) {
    final state = actorModel.isVisibleByOrder ||
        (actorModel.isScenarioDone
            ? widget.allowContinueVisibility
            : widget.allowInitialVisibility);

    if (visibleState != state || (visibleState && state)) {
      visibleState = state;
      parentVisibleNotifier.value = visibleState; // 부모 상태 업데이트
      if (visibleState) {
        widget.scenario.actorBuildCallback?.call();
      }
    }
  }
}

class _EmptyController extends ScenarioController {
  @override
  Scenario create() {
    return Combine.and([]);
  }
}

class And {
  static const String ALL_DONE = combiner.And.ALL_DONE;
  static const String ONE_DONE = combiner.And.ONE_DONE;
}

/// MultiActor의 visibleState를 하위 Actor들에게 전달하기 위한 InheritedWidget
class MultiActorInheritedNotifier extends InheritedWidget {
  final ValueNotifier<bool> notifier;

  const MultiActorInheritedNotifier({
    required this.notifier,
    required super.child,
  });

  static ValueNotifier<bool>? of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<MultiActorInheritedNotifier>()
        ?.notifier;
  }

  @override
  bool updateShouldNotify(MultiActorInheritedNotifier oldWidget) {
    return notifier != oldWidget.notifier;
  }
}
