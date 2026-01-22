import 'dart:io';

import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/scene.model.dart';
import 'package:provider/provider.dart';

enum VideoSourceType {
  asset,
  file,
  network,
}

@SceneReflectable()
class VideoScene extends StatefulWidget {
  final List<String> playAssets;
  final List<File> playFiles;
  final List<Widget> actors;
  final VideoSourceType sourceType;
  final Widget? layer;
  final bool isSequencedScene;
  final OnDoneScenarioCallback? onDoneScenario;
  final VoidCallback? onVideoLoaded;
  final Scenario Function(List<Scenario>) combiner;

  /// 크롬에서 videoRecording 시 음수 duration이 발생하는 버그 존재.
  ///
  /// 해당 비디오를 재생하기 위해서는 duration을 강제로 덮어써야함.
  ///
  /// 이때 사용하기 위한 duration
  final Duration? duration;

  VideoScene.asset({
    super.key,
    required this.actors,
    required this.playAssets,
    this.layer,
    this.isSequencedScene = false,
    this.duration,
    this.onDoneScenario,
    this.onVideoLoaded,
    this.combiner = Combine.next,
  })  : sourceType = VideoSourceType.asset,
        playFiles = [];

  const VideoScene.file({
    super.key,
    required this.actors,
    required this.playFiles,
    this.layer,
    this.isSequencedScene = false,
    this.duration,
    this.onDoneScenario,
    this.onVideoLoaded,
    this.combiner = Combine.next,
  })  : sourceType = VideoSourceType.file,
        playAssets = const [];

  VideoScene.network({
    super.key,
    required this.actors,
    required this.playAssets,
    this.layer,
    this.isSequencedScene = false,
    this.duration,
    this.onDoneScenario,
    this.onVideoLoaded,
    this.combiner = Combine.next,
  })  : sourceType = VideoSourceType.network,
        playFiles = [];

  @override
  State<VideoScene> createState() => _VideoSceneState();
}

class _VideoSceneState extends State<VideoScene> {
  late final VideoPlayerController videoPlayerController;
  final GlobalKey globalKey = GlobalKey();
  VoidCallback? videoPlayerControllerListener;
  bool videoControllerInitialized = false;

  @override
  void initState() {
    videoPlayerController = createVideoPlayer();

    videoPlayerController
        .loadAsset(
      (widget.sourceType == VideoSourceType.asset ||
              widget.sourceType == VideoSourceType.network)
          ? widget.playAssets
          : widget.playFiles.map((file) => file.path).toList(),
      widget.sourceType,
    )
        .then((_) {
      /// TODO : VIDEO_OPTIMIZATION
      /// 크롬에서 videoRecording 시 음수 duration이 발생하는 버그 존재.
      /// 해당 비디오를 재생하기 위해서는 duration을 강제로 덮어써야함.
      // if (widget.duration != null) {
      //   videoPlayerController.value =
      //       videoPlayerController.value.copyWith(duration: widget.duration);
      // }
      setState(
        () {
          videoControllerInitialized = true;

          WidgetsBinding.instance.addPostFrameCallback((_) {
            widget.onVideoLoaded?.call();
          });
        },
      );
    });

    super.initState();
  }

  @override
  void dispose() {
    videoPlayerController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!videoControllerInitialized) return const SizedBox.shrink();
    return ChangeNotifierProvider(
      create: (_) => SceneModel.video(
        videoPlayerController: videoPlayerController,
        isSequencedScene: widget.isSequencedScene,
        onDoneScenario: widget.onDoneScenario,
      ),
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();

        /// ScenarioController의 인스턴스에서 구현된 connect 함수를 실행
        ///
        /// 각 시나리오에서 상대 시나리오의 Sign(module)을 참조(SceneModel.connect)하게 되는데,
        /// 이때 Actor(ScenarioController)의 위치에 따라 아직 SceneModel._actors에 추가 되지 않은
        /// Actor의 module을 참조하는 현상이 발생
        ///
        /// 이를 해결하기 위해, Scene 하위의 Actor가 화면에 그려진 후(addPostFrameCallback 활용)
        /// 각 Actor의 controller.connect를 호출하여 참조 관계를 생성함
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final SceneModel sceneModel = context.read<SceneModel>();
          for (final controller in sceneModel.actorControllers) {
            controller.connect(sceneModel.addPlayerToTargetModule);
          }
        });

        return child;
      },
      child: _VideoSceneBridge(
        actors: widget.actors,
        originSize: videoPlayerController.size,
        playerAreaKey: globalKey,
        combiner: widget.combiner,
        child: Center(
          child: AspectRatio(
            aspectRatio: videoPlayerController.aspectRatio,
            key: globalKey,
            child: Stack(
              children: [
                videoPlayerController.videoPlayer(),
                widget.layer ?? const SizedBox.shrink(),
                ...widget.actors,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// SceneModel의 _modules에 접근해 quark를 재합성하고(or)
/// 이를 actors의 scenarioController.quark에 덮어 씌우기 위한
/// SceneModel <-> actor 사이의 bridge class
class _VideoSceneBridge extends StatefulWidget {
  final Widget child;
  final List<Widget> actors;
  final Size originSize;
  final GlobalKey playerAreaKey;
  final Scenario Function(List<Scenario>) combiner;

  const _VideoSceneBridge({
    required this.actors,
    required this.child,
    required this.originSize,
    required this.playerAreaKey,
    required this.combiner,
  });

  @override
  State<_VideoSceneBridge> createState() => __VideoSceneBridgeState();
}

class __VideoSceneBridgeState extends State<_VideoSceneBridge>
    with WidgetsBindingObserver {
  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);

    super.initState();

    /// MultiActor와 함께 사용하게 될 경우
    /// MultiActor 내부 ChangeNotifierProvider.builder에서 addPostFrameCallback의
    /// Callback으로 MultiActor의 scenarioController, actorModel, scenario가 완성 된 후
    /// 아래 scenario 덮어쓰기 과정이 진행되도록. 의도적으로 Future.delayed 사용.
    ///
    /// 랜더링 끝난 직후, addPostfFrameCallback 실행
    /// 다음 이벤트 루프에서, Future.delayed 실행
    ///
    /// 위 서술한 과정 제대로 진행되지 않을 시, MultiActor의 Actor가 제대로 합성 트리상에 등록되지 않게됨.
    Future.delayed(
      Duration.zero,
      () {
        final sceneModel = context.read<SceneModel>();

        final quark = sceneModel.create(widget.combiner);
        for (final actor in widget.actors) {
          if (actor is Actor) {
            actor.scenario.quark = quark;
          }
          if (actor is MultiActor) {
            actor.scenario.quark = quark;
          }
        }

        _calculateShirinkageRate();
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateShirinkageRate();
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  void _calculateShirinkageRate() {
    final box =
        widget.playerAreaKey.currentContext?.findRenderObject() as RenderBox?;

    if (box != null) {
      context.read<SceneModel>().setVideoSceneSize(box.size);
      context.read<SceneModel>().changeScale(
            widget.originSize == Size.zero
                ? 1
                : box.size.width / widget.originSize.width,
            widget.originSize == Size.zero
                ? 1
                : box.size.height / widget.originSize.height,
          );
    }
  }
}
