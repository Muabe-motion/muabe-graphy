// ignore_for_file: avoid_setters_without_getters

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart' hide Element;
import 'package:graphy/graphy.dart';
import 'package:graphy/src/detector/detector.dart';
import 'package:graphy/src/model/models.dart';
import 'package:graphy/src/quark/module/module.dart';
import 'package:provider/provider.dart';
import 'package:quark/core/management/event_manager.dart';
import 'package:quark/muabe_quark.dart';

typedef Scenario = Element;
typedef ConnectionBuilder = Function({
  required String targetName,
  required String actionID,
  required List<Role> roles,
  required ScenarioController self,
});

@ScenarioControllerReflectable()
abstract class ScenarioController<T> extends ChangeNotifier {
  Quark? multiActorQuark;

  late Quark _quark;
  late BuildContext _context;
  late SceneModel _sceneModel;
  late ActorModel _actorModel;

  bool _needInitialized = true;

  bool get needInitialized => _needInitialized;
  SceneModel get sceneModel => _sceneModel;
  ActorModel get actorModel => _actorModel;
  Quark get quark => _quark;

  String? layerId;

  set quark(Quark newQuark) => _quark = newQuark;

  String? actorReplaceableAsset;
  Autostart actorAutoStart = Autostart.no;
  Duration? actorReplaceableDuration;

  /// gif, webP 등 animationController 기반 ScenarioController에서 사용되는
  /// AnimationStatusListener
  Function()? listener;

  // GestureDetectorType 세팅 될 때 recognizer가 추가됨
  final Map<Type, GestureRecognizerFactory<GestureRecognizer>> _gestures = {};
  Map<Type, GestureRecognizerFactory<GestureRecognizer>> get gestures =>
      _gestures;

  /// Actor가 Build 되면서 바로 실행되어야 하는 시나리오가 존재할 경우
  /// Action을 play 하기 위한 콜백함수
  /// [ActorBuildDetector] 참조
  ///
  /// Actor의 build 함수 내부 ScenarioController의 initialize 이후 호출됨
  VoidCallback? actorBuildCallback;
  bool isActorBuildCallbackCalled = false;
  late Scenario scenario;

  void initialize(
    BuildContext context,
    T? controller, {
    bool allowInitialActing = true,
    bool allowContinueActing = true,
    bool isInMultiActor = false,
  }) {
    _context = context;
    _sceneModel = context.read<SceneModel>();
    _actorModel = context.read<ActorModel>();

    // detector 초기화
    dragGestureDetector = DragGestureDetector(context);
    tapGestureDetector = TapGestureDetector();
    longPressGestureDetector = LongPressGestureDetector();
    accelerometerDetector = AccelerometerDetector();
    soundDetector = SoundDetector();
    poseDetector = GraphyPoseDetector();
    lightDetector = LightDetector();

    actorBuildDetector = ActorBuildDetector();
    scenarioDoneDetector = ScenarioDoneDetector();
    collisionDetector = CollisionDetector();

    scenario = create();
    scenario.activate = allowInitialActing;

    scenario.eventManager.addStateEvent(
      ActorScenarioStateEvent(
        actorContext: _context,
        allowContinueActing: allowContinueActing,
      ),
    );

    _quark = Quark(scenario);

    _needInitialized = false;

    /// VideoScene에서 사용되는 Quark를 만들기 위한 코드
    /// 자식 노드들의 module을 or로 재합성하여 배경 비디오를
    /// 컨트롤 하기 위함
    /// isInMultiActor = true인경우, 즉 MultiActor 에 추가된 Actor의 경우는
    /// MultiActor 단에서 Combine 트리에 scenario가 추가되기 때문에 중복으로 addScenario될 경우
    /// 전체 합성 트리 동작에 오류 발생
    if (!isInMultiActor) {
      _sceneModel.addScenario(scenario);
    }

    WidgetsBinding.instance.addPostFrameCallback(
      (timeStamp) {
        notifyListeners();
      },
    );
  }

  void play(List<ActionPlugin<dynamic>> actions) {
    if (actions.isEmpty) return;

    (multiActorQuark ?? _quark).play(actions);
  }

  /// 시나리오 커스텀 생성 시 사용되는 메소드
  Scenario custom<U>(
    List<RawSign<Detector, U>> signs,
    List<Role<Behavior<U>, dynamic>> roles, {
    U? min,
    U? max,
  }) {
    late Module module;

    if (U == double) {
      module = DoubleModule(
        min: min as double?,
        max: max as double?,
      );
    } else if (U == EventStateInfo) {
      module = EventStateModule(max: max as EventStateInfo?);
    } else {
      throw ArgumentError('Generic type U must be specified.');
    }

    return _generate(
      signs,
      module,
      roles,
    );
  }

  /// reflection에서 사용되는 전용 메소드
  /// json 파싱을 통해 데이터가 삽입되기 때문에 유연한 처리를 위해
  /// 제너릭 타입을 없앤 버전
  ///
  /// 일반적으로는 사용하지 않을것을 권장
  Scenario refelctionCustom(
    List signs,
    List roles, {
    dynamic min,
    dynamic max,
  }) {
    late Module module;
    final type = signs.first.runtimeType;

    if (type == RawSign<Detector, double>) {
      module = DoubleModule(
        min: min as double?,
        max: max as double?,
      );
    } else if (type == RawSign<Detector, EventStateInfo>) {
      module = EventStateModule(max: max as EventStateInfo?);
    }

    return _generate(
      signs.map((sign) => sign as RawSign).toList(),
      module,
      roles.map((role) => role as Role).toList(),
    );
  }

  /// 프리셋을 이용한 시나리오 생성 시 사용되는 메소드
  Scenario generate(
    Sign sign,
    List<Role> roles,
  ) {
    return _generate(
      [sign],
      sign.module,
      roles,
    );
  }

  Scenario _generate(
    List<RawSign> signs,
    Module module,
    List<Role> roles,
  ) {
    for (final sign in signs) {
      sign.detector.init(this);

      if (sign.translator != null) {
        module.addTranslator(sign.translator!);
      }
      sceneModel.setActorScenarios(
        _actorModel.actorName,
        sign.actionID,
        module,
      );
    }

    _addRoles(module, roles);

    return module;
  }

  void _addRoles(Module module, List<Role> roles) {
    final ActorModel actor = _context.read<ActorModel>();

    for (final role in roles) {
      role.initialize(actor);
      module.addPlayer(role);
    }
  }

  Scenario create();

  /// 시나리오 간의 참조 관계를 생성하기 위해 호출되는 메소드
  void connect(ConnectionBuilder connectionBuilder) {}

  void changeActorAsset(
    String newAsset, [
    Autostart? autoStart,
    Duration? duration,
  ]) {
    actorReplaceableAsset = newAsset;
    if (autoStart != null) {
      actorAutoStart = autoStart;
    }

    actorReplaceableDuration = duration;

    notifyListeners();
  }

  /// TODO 이런식으로 디텍터가 전부다 인스턴스화 무조건 될거야
  /// 여기도 최적화 할 수 있을지 한 번 봐야겠지?
  ///
  /// ===============================================================
  ///
  /// GestureDetector을 사용할때 미리 인스턴스화 한 것을 사용하는 이유:
  ///
  /// 각 detector 내부에 callback Map을(onUpadateListeners, onStartListeners 같은) 동일한 것을 이용하기 위함
  /// 그렇지 않으면, callback map은 putIfAbscent로 추가하기 때문에
  /// 여러개의 Detector를 사용할 경우 첫 Detector 이후 Detector는 동작하지 않게 될 수 있음
  /// [ActorBuildDetector],[AccelerometerDetector]는 그때그때 인스턴스화 해서 사용해도 되지만 용법을 통일하기 위해 함께 선언
  late DragGestureDetector dragGestureDetector;
  late TapGestureDetector tapGestureDetector;
  late LongPressGestureDetector longPressGestureDetector;
  late AccelerometerDetector accelerometerDetector;
  late SoundDetector soundDetector;
  late GraphyPoseDetector poseDetector;
  late LightDetector lightDetector;

  late ActorBuildDetector actorBuildDetector;
  late ScenarioDoneDetector scenarioDoneDetector;
  late CollisionDetector collisionDetector;

  @override
  void dispose() {
    // 카메라 종료를 위해 dispose 처리 필수
    poseDetector.dispose();
    super.dispose();
  }
}

class ActorScenarioStateEvent extends ElementStateEvent {
  final BuildContext actorContext;
  final bool allowContinueActing;

  ActorScenarioStateEvent({
    required this.actorContext,
    required this.allowContinueActing,
  });

  @override
  void onDone(Element<Behavior> element) {
    final actorModel = actorContext.read<ActorModel>();
    final sceneModel = actorContext.read<SceneModel>();

    element.activate = allowContinueActing;

    sceneModel
      ..popActorAndEnterScene(actorModel.actorName)
      ..executeOnDoneCallback(
        name: actorModel.actorName,
        controller: actorModel.controller,
      );

    // TODO WidgetsBinding.instance.addPostFrameCallback 이거 왜 썼는지 다시 한번 테스트 해봐야함
    // WidgetsBinding.instance.addPostFrameCallback(
    //   (_) {
    actorModel
      ..setScenarioState(true)
      ..exitFromScene();
    //   },
    // );
  }

  @override
  void onProgress(Element<Behavior> element) {
    actorContext.read<ActorModel>().setScenarioState(false);
  }

  @override
  void onReady(Element<Behavior> element) {
    // TODO: implement onReady
  }
}

@ScenarioControllerReflectable()
@ScenarioControllerType('ScenarioController')
class ScenarioControllerInterface extends ScenarioController {
  late Scenario Function() generator;

  @override
  Scenario create() {
    return generator();
  }
}
