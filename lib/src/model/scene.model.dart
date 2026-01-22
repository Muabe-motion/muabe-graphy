import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/actor/actor_info.dart';
import 'package:graphy/src/collision/collision_system.dart';
import 'package:graphy/src/model/actor_model.dart';
import 'package:graphy/src/role/audio/audio_player_interface.dart';
import 'package:graphy/src/scene/scene_stream_manager.dart';
import 'package:quark/core/module.dart';
import 'package:quark/core/quark.dart';

typedef OnDoneScenarioCallback = Function(
    String name, ScenarioController controller,
    [bool? isPlayerDone]);

class SceneModel extends ChangeNotifier {
  final VideoPlayerController? videoPlayerController;
  final Map<String, VideoPlayerController> videoPlayerConrollerMap = {};
  final Map<String, TransparentVideoPlayerController>
      transparentVideoPlayerConrollerMap = {};

  final SceneStreamManager sceneStreamManager = SceneStreamManager();
  final Map<String, ActorInfo> _actors = {};
  final List<Scenario> _scenarios = [];

  late final CollisionSystem collisionSystem;

  //  ActorQueue의 원본 리스트를 기억하기 위한 변수
  final LinkedHashMap<int, ActorModel> _actorQueueMemory = LinkedHashMap();
  final LinkedHashMap<int, ActorModel> _actorQueue = LinkedHashMap();

  final Map<String, AudioPlayerInterface> _audioPlayers = {};

  final bool isSequencedScene;
  final _ScenarioArchive archive = _ScenarioArchive();

  List<ScenarioController> get actorControllers =>
      _actors.values.map((actorInfo) => actorInfo.controller).toList();

  double scaleX = 1;
  double scaleY = 1;
  ImageProvider? _backgroundImageProvider;
  ImageInfo? _imageInfo;
  bool _sceneStarted = false;

  /// VideoScene에서 사용되는 Size
  /// Actor.videoControl 타입에서 자신에게 지정된 height, width 값과 상관없이
  /// isExpand 가 true로 설정될 경우 videoSceneOriginSize을 사용하여 전체 video의 크기만큼
  /// Actor의 크기를 지정하는데 사용된다.
  Size videoSceneFullSize = Size.zero;

  OnDoneScenarioCallback? onDoneScenario;

  SceneModel({
    this.isSequencedScene = false,
    this.onDoneScenario,
  }) : videoPlayerController = null {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      collisionSystem = CollisionSystem(actorInfos: _actors);
    });
  }

  SceneModel.video({
    required this.videoPlayerController,
    this.isSequencedScene = false,
    this.onDoneScenario,
  }) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      collisionSystem = CollisionSystem(actorInfos: _actors);
    });
  }

  @override
  void dispose() {
    sceneStreamManager.dispose();
    for (final player in _audioPlayers.values) {
      player.dispose();
    }

    super.dispose();
  }

  void addScenario(Scenario scenario) {
    _scenarios.add(scenario);
  }

  Quark create(Scenario Function(List<Scenario>) combiner) {
    return Quark(combiner.call(_scenarios));
  }

  /// 다른 Actor에 의해 컨트롤 될 수 있도록 타겟 Actor 명단에 등록하기 위한 메소드
  /// Actor init 시 호출
  void registActorInfo(ActorInfo info) {
    _actors[info.name] = info;
  }

  /// ScenarioController 내부 module 생성 시 호출
  void setActorScenarios(
    String actorName,
    String actionID,
    Scenario module,
  ) {
    _actors[actorName]?.scenarios[actionID] = module;
  }

  void addPlayerToTargetModule({
    required String targetName,
    required String actionID,
    required List<Role> roles,
    required ScenarioController self,
  }) {
    final ActorInfo? actor = _actors[targetName];
    final Module? scenario = actor?.scenarios[actionID] as Module?;

    for (final role in roles) {
      role.initialize(self.actorModel);

      scenario?.addPlayer(role..quark = actor?.controller.quark);
    }
  }

  void changeScale(double x, double y) {
    if (scaleX == x && scaleY == y) {
      return;
    }
    scaleX = x;
    scaleY = y;

    notifyListeners();
  }

  void setVideoSceneSize(Size size) {
    videoSceneFullSize = size;

    notifyListeners();
  }

  void notifyBackgroundChanged(BuildContext backgroundContext) {
    if (_imageInfo == null) {
      return;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final scale = _calculateScale(backgroundContext, _imageInfo!);
      changeScale(scale.$1, scale.$2);
    });
  }

  void notifyBackgroundLoaded(
    ImageProvider image,
    BuildContext backgroundContext,
  ) {
    _backgroundImageProvider = image;

    final stream = _backgroundImageProvider?.resolve(ImageConfiguration.empty);

    late final ImageStreamListener listener;
    listener = ImageStreamListener(
      (info, __) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) {
            _imageInfo = info;

            final scale = _calculateScale(backgroundContext, info);
            changeScale(scale.$1, scale.$2);
          },
        );
        stream?.removeListener(listener);
      },
    );

    stream?.addListener(listener);
  }

  (double scaleX, double scaleY) _calculateScale(
    BuildContext context,
    ImageInfo info,
  ) {
    final box = context.findRenderObject() as RenderBox?;

    final scaleX = box!.size.width / info.image.width;
    final scaleY = box.size.height / info.image.height;

    return (scaleX, scaleY);
  }

  void addActor(ActorModel actorModel) {
    _actorQueue.putIfAbsent(actorModel.hashCode, () => actorModel);
    _actorQueueMemory.putIfAbsent(actorModel.hashCode, () => actorModel);

    if (!_sceneStarted) {
      /// 최초 Actor 추가될 때 바로 Scene에 등장시키기 위해 실행
      _sceneStarted = true;
      popActorAndEnterScene(actorModel.actorName);
    }
  }

  void popActorAndEnterScene(String actorName) {
    final isActorInQueue =
        _actorQueueMemory.values.any((actor) => actor.actorName == actorName);

    if (_actorQueue.isEmpty || !isSequencedScene || !isActorInQueue) return;

    final actorKey = _actorQueue.entries.first.key;

    final actor = _actorQueue[actorKey];
    actor?.enterToScene();

    _actorQueue.remove(actorKey);
  }

  void executeOnDoneCallback(
      {required String name, required ScenarioController controller}) {
    onDoneScenario?.call(name, controller);
  }

  void addAudioPlayer(
      {required String id, required AudioPlayerInterface player}) {
    if (_audioPlayers[id] != null) {
      _audioPlayers[id]!.dispose();
    }

    _audioPlayers[id] = player;
  }

  AudioPlayerInterface? Function(String) get audioPlayer =>
      (String id) => _audioPlayers[id];

  // ============================================================
  // LayerScene 관련 - Layer 초기화 상태 추적
  // ============================================================
  //
  // LayerScene에서 Actor들을 렌더링하기 위해서는 두 가지 조건이 필요:
  // 1. Actor의 scenario.layerId 주입 완료 (LayerWidget 생성자에서 동기 실행)
  // 2. 비디오 컨트롤러 초기화 완료 (비동기)
  //
  // 이 필드들은 모든 LayerWidget의 초기화 완료 여부를 추적하여
  // LayerScene이 적절한 시점에 Actor들을 렌더링할 수 있도록 함
  //
  // 흐름:
  // 1. LayerScene.initState() → setExpectedLayerCount(layers.length)
  // 2. 각 LayerWidget.initializeController() 완료 → markLayerAsInitialized(id)
  // 3. allLayersInitialized == true → LayerScene이 Actor들 렌더링
  // ============================================================

  /// 초기화 완료된 Layer의 id 집합
  final Set<String> _initializedLayerIds = {};

  /// LayerScene에서 설정한 예상 Layer 수
  int _expectedLayerCount = 0;

  /// LayerScene에서 예상 Layer 수를 설정
  /// LayerScene.initState()에서 호출됨
  void setExpectedLayerCount(int count) {
    if (_expectedLayerCount != count) {
      _expectedLayerCount = count;
    }
  }

  /// LayerWidget이 초기화 완료 시 호출
  /// 모든 Layer가 초기화되면 notifyListeners()로 LayerScene에 알림
  void markLayerAsInitialized(String layerId) {
    if (_initializedLayerIds.add(layerId)) {
      notifyListeners();
    }
  }

  /// 모든 Layer가 초기화되었는지 확인
  /// LayerScene의 Consumer에서 이 값을 확인하여 Actor 렌더링 여부 결정
  bool get allLayersInitialized =>
      _expectedLayerCount > 0 &&
      _initializedLayerIds.length >= _expectedLayerCount;
}

class _ScenarioArchive {
  final Map<String, Module> scenarios = {};
}
