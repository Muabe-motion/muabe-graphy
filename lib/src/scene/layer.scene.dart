import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/models.dart';
import 'package:provider/provider.dart';

/// Layer의 비디오 타입
enum LayerType {
  /// 일반 비디오 (불투명)
  video,

  /// 투명 비디오 (알파 채널 지원)
  transparent,
}

/// LayerScene은 여러 LayerWidget을 관리하고 렌더링하는 컨테이너 위젯
///
/// ## 핵심 기능
/// - 여러 LayerWidget을 Stack으로 렌더링
/// - 모든 Layer의 초기화 완료 후 Actor들을 렌더링
///
/// ## 초기화 흐름
/// 1. LayerScene 생성 시 예상 layer 수를 SceneModel에 설정
/// 2. 각 LayerWidget이 비디오 컨트롤러 초기화 완료 시 SceneModel에 알림
/// 3. 모든 LayerWidget 초기화 완료 시 Actor들이 Stack에 추가됨
///
/// ## 렌더링 순서 (Stack)
/// ```
/// [LayerWidget들 (비디오 배경)]
/// [모든 Actor들 (상호작용 요소)] <- 모든 Layer 초기화 후 표시
/// ```
///
/// ## 사용 예시
/// ```dart
/// LayerScene(layers: [
///   LayerWidget(
///     asset: 'assets/background.mp4',
///     actors: [Actor.videoControl(scenario: ctrl, ...)],
///   ),
///   LayerWidget.transparent(
///     asset: 'assets/character.mp4',
///     actors: [Actor.layerControl(scenario: ctrl2, ...)],
///   ),
/// ])
/// ```
@SceneReflectable()
class LayerScene extends StatefulWidget {
  /// 이 Scene에 포함된 LayerWidget 목록
  final Size resolution;
  final List<LayerWidget> layers;
  final List<Widget> actors;

  const LayerScene({
    super.key,
    required this.resolution,
    required this.layers,
    required this.actors,
  });

  @override
  State<LayerScene> createState() => _LayerSceneState();
}

class _LayerSceneState extends State<LayerScene> with WidgetsBindingObserver {
  final SceneModel _sceneModel = SceneModel();
  final GlobalKey globalKey = GlobalKey();
  Size rate = const Size(1, 1);

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);

    super.initState();
    // SceneModel에 예상 layer 수 설정
    // 모든 layer가 초기화 완료를 알릴 때까지 Actor 렌더링을 대기
    _sceneModel.setExpectedLayerCount(widget.layers.length);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateShirinkageRate();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    _sceneModel.dispose();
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
    return ChangeNotifierProvider.value(
      value: _sceneModel,
      builder: (context, _) {
        // Consumer로 SceneModel 변경 감지
        // LayerWidget이 초기화 완료 시 notifyListeners() 호출 → 리빌드
        return Consumer<SceneModel>(
          builder: (context, sceneModel, _) {
            return Center(
              child: AspectRatio(
                aspectRatio: widget.resolution.width / widget.resolution.height,
                child: Container(
                  key: globalKey,
                  width: MediaQuery.of(context).size.width,
                  height: MediaQuery.of(context).size.height,
                  color: Colors.lightGreen.withValues(alpha: 0.5),
                  child: Stack(
                    children: [
                      // 1. 모든 LayerWidget (비디오 배경들)
                      ...widget.layers,
                      // 2. 모든 Layer 초기화 완료 시 Actor들 렌더링
                      if (sceneModel.allLayersInitialized)
                        ..._collectAllActors(),
                      if (sceneModel.allLayersInitialized) ...widget.actors,
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _calculateShirinkageRate() {
    final box = globalKey.currentContext?.findRenderObject() as RenderBox?;

    double widthRate = 1;
    double heightRate = 1;
    if (box != null) {
      widthRate = box.size.width / widget.resolution.width;
      heightRate = box.size.height / widget.resolution.height;

      rate = Size(
        widthRate,
        heightRate,
      );
      _sceneModel.setVideoSceneSize(box.size);
      _sceneModel.changeScale(widthRate, heightRate);
    }
  }

  /// 모든 LayerWidget의 actors를 수집하여 반환
  List<Widget> _collectAllActors() {
    return widget.layers.expand((layer) => layer.actors).toList();
  }
}

/// LayerWidget은 비디오 배경과 연관된 Actor들을 그룹화하는 단위
///
/// ## 핵심 기능
/// - 비디오 컨트롤러 생성 및 초기화
/// - Actor들에게 자신의 layerId 주입
/// - 초기화 완료 시 SceneModel에 알림
///
/// ## 초기화 조건 (두 가지 모두 충족 필요)
/// 1. Actor의 scenario.layerId 주입 (생성자에서 동기 실행)
/// 2. 비디오 컨트롤러 초기화 완료 (비동기)
///
/// ## Actor가 컨트롤러를 찾는 방법
/// Actor는 build() 시점에 scenario.layerId를 사용하여
/// SceneModel의 Map에서 해당 Layer의 컨트롤러를 조회함:
/// - videoControlType → sceneModel.videoPlayerConrollerMap[layerId]
/// - layerControlType → sceneModel.transparentVideoPlayerConrollerMap[layerId]
class LayerWidget extends StatefulWidget {
  /// 이 Layer에 속한 Actor 위젯들
  final List<Widget> actors;

  /// 비디오 에셋 경로
  final String asset;

  /// Layer 타입 (video 또는 transparent)
  final LayerType type;

  /// Layer의 고유 식별자 (생성 시 자동 생성)
  /// Actor가 자신이 속한 Layer를 식별하는 데 사용됨
  final String id;

  /// 일반 비디오 Layer 생성
  ///
  /// [actors]에 포함된 모든 Actor의 scenario.layerId에 이 Layer의 id가 주입됨
  LayerWidget({
    super.key,
    required this.actors,
    required this.asset,
  })  : type = LayerType.video,
        id = UniqueKey().toString() {
    // Actor들에게 자신이 속한 Layer의 id를 주입
    for (final actor in actors) {
      if (actor is Actor) {
        actor.scenario.layerId = id;
      }
    }
  }

  /// 투명 비디오 Layer 생성 (알파 채널 지원)
  ///
  /// [actors]에 포함된 모든 Actor의 scenario.layerId에 이 Layer의 id가 주입됨
  LayerWidget.transparent({
    super.key,
    required this.actors,
    required this.asset,
  })  : type = LayerType.transparent,
        id = UniqueKey().toString() {
    // Actor들에게 자신이 속한 Layer의 id를 주입
    for (final actor in actors) {
      if (actor is Actor) {
        actor.scenario.layerId = id;
      }
    }
  }

  @override
  State<LayerWidget> createState() => _LayerWidgetState();
}

class _LayerWidgetState extends State<LayerWidget> {
  Future<void>? _initFuture;

  VideoPlayerController? videoPlayerController;
  TransparentVideoPlayerController? transparentVideoPlayerController;

  @override
  void initState() {
    super.initState();
    // 비디오 컨트롤러 초기화 시작
    _initFuture = initializeController(
      context.read<SceneModel>(),
    );
  }

  /// 비디오 컨트롤러를 초기화하고 SceneModel의 Map에 등록
  ///
  /// LayerType에 따라 적절한 컨트롤러 생성:
  /// - video: VideoPlayerController → videoPlayerConrollerMap
  /// - transparent: TransparentVideoPlayerController → transparentVideoPlayerConrollerMap
  ///
  /// 초기화 완료 시 [SceneModel.markLayerAsInitialized]를 호출하여
  /// LayerScene에 준비 완료를 알림
  Future<void> initializeController(SceneModel sceneModel) async {
    if (widget.type == LayerType.video) {
      videoPlayerController = createVideoPlayer();
      await videoPlayerController?.loadAsset(
        [widget.asset],
        VideoSourceType.asset,
      );

      // SceneModel의 Map에 {layerId: controller} 등록
      sceneModel.videoPlayerConrollerMap.putIfAbsent(
        widget.id,
        () => videoPlayerController!,
      );
    } else {
      transparentVideoPlayerController = TransparentVideoPlayerController();
      await transparentVideoPlayerController?.initialize(widget.asset);

      // SceneModel의 Map에 {layerId: controller} 등록
      sceneModel.transparentVideoPlayerConrollerMap.putIfAbsent(
        widget.id,
        () => transparentVideoPlayerController!,
      );
    }

    // 초기화 완료를 SceneModel에 알림 → LayerScene이 Actor 렌더링 시작
    sceneModel.markLayerAsInitialized(widget.id);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _initFuture,
      builder: (context, snapshot) {
        // 컨트롤러 초기화 대기 중
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }

        // 일반 비디오 플레이어 렌더링
        if (videoPlayerController != null) {
          return Center(
            child: AspectRatio(
              aspectRatio: videoPlayerController!.aspectRatio,
              child: videoPlayerController!.videoPlayer(),
            ),
          );
        }

        // 투명 비디오 플레이어 렌더링
        if (transparentVideoPlayerController != null) {
          return Center(
            child: AspectRatio(
              aspectRatio:
                  transparentVideoPlayerController!.value.size?.aspectRatio ??
                      1,
              child: TransparentVideoPlayer(
                player: transparentVideoPlayerController!,
              ),
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}
