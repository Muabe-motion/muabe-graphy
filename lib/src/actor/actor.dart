// ignore_for_file: avoid_bool_literals_in_conditional_expressions

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gif/gif.dart' hide Autostart;
import 'package:graphy/graphy.dart';
import 'package:graphy/src/actor/actor_info.dart';
import 'package:graphy/src/actor/actor_type.dart';
import 'package:graphy/src/model/models.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

@ActorReflectable()
class Actor extends StatefulWidget {
  final ActorType type;
  final String? name;
  final Offset initialPosition;
  final double initialScale;
  final ScenarioController scenario;
  final Widget? child;
  final AlignmentGeometry align;
  final double xAxisCorrection;
  final double yAxisCorrection;
  final double zAxisCorrection;
  final double? height;
  final double? width;
  final String asset;
  final List<String> playAssets;
  final Color? sectionColor;
  final double? scaleX;
  final double? scaleY;
  final bool useNetwork;
  final Autostart? autoStart;
  final Duration? layerDuration;
  final double? layerFPS;
  final bool isInMultiActor;
  final Collider? collider;

  /// VideoScene에 사용되는 Actor의 경우에 true로 설정하여
  /// video 전체를 덮는 Actor로 만들 수 있음
  /// 이 경우 width, height는 무시함
  final bool isExpand;
  //
  final bool allowInitialActing;
  final bool allowInitialVisibility;
  final bool allowContinueActing;
  final bool allowContinueVisibility;
  final bool isChildTransparent;

  Actor({
    super.key,
    required this.scenario,
    required this.child,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
  })  : asset = '',
        playAssets = [],
        sectionColor = null,
        type = ActorType(),
        isExpand = false,
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.image({
    super.key,
    required this.scenario,
    required this.asset,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
  })  : playAssets = [],
        child = Container(),
        sectionColor = null,
        type = ActorType.image(),
        isExpand = false,
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.lottie({
    super.key,
    required this.scenario,
    required this.asset,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
  })  : playAssets = [],
        child = Container(),
        sectionColor = null,
        type = ActorType.lottie(),
        isExpand = false,
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.gif({
    super.key,
    required this.scenario,
    required this.asset,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
  })  : playAssets = [],
        child = Container(),
        sectionColor = null,
        type = ActorType.gif(),
        isExpand = false,
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.webP({
    super.key,
    required this.scenario,
    required this.asset,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
  })  : playAssets = [],
        child = Container(),
        sectionColor = null,
        type = ActorType.webP(),
        isExpand = false,
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.video({
    super.key,
    required this.scenario,
    required this.playAssets,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
  })  : asset = '',
        child = Container(),
        sectionColor = null,
        type = ActorType.video(),
        isExpand = false,
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.videoNetwork({
    super.key,
    required this.scenario,
    required this.playAssets,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
  })  : asset = '',
        child = Container(),
        sectionColor = null,
        type = ActorType.video(),
        isExpand = false,
        useNetwork = true,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.layer({
    super.key,
    required this.scenario,
    required this.asset,
    this.name,
    this.initialPosition = Offset.zero,
    this.initialScale = 1.0,
    this.sectionColor = Colors.transparent,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0.0,
    this.yAxisCorrection = 0.0,
    this.zAxisCorrection = 0.0,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.autoStart = Autostart.loop,
    this.layerDuration,
    this.layerFPS,
    this.isInMultiActor = false,
    this.collider,
  })  : child = Container(),
        playAssets = [],
        type = ActorType.layer(),
        isExpand = false,
        useNetwork = false;

  Actor.videoContol({
    required this.scenario,
    this.name,
    this.height,
    this.width,
    required this.initialPosition,
    this.initialScale = 1.0,
    this.sectionColor = Colors.transparent,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.isExpand = false,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
    this.child,
  })  : asset = '',
        playAssets = [],
        xAxisCorrection = 0.0,
        yAxisCorrection = 0.0,
        zAxisCorrection = 0.0,
        align = Alignment.center,
        type = ActorType.videoControl(),
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  Actor.layerControl({
    required this.scenario,
    this.name,
    this.height,
    this.width,
    required this.initialPosition,
    this.initialScale = 1.0,
    this.sectionColor = Colors.transparent,
    this.scaleX = 1.0,
    this.scaleY = 1.0,
    this.isExpand = false,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.isChildTransparent = false,
    this.isInMultiActor = false,
    this.collider,
    this.child,
  })  : asset = '',
        playAssets = [],
        xAxisCorrection = 0.0,
        yAxisCorrection = 0.0,
        zAxisCorrection = 0.0,
        align = Alignment.center,
        type = ActorType.layerControl(),
        useNetwork = false,
        autoStart = null,
        layerDuration = null,
        layerFPS = null;

  @override
  State<Actor> createState() => ActorState();
}

class ActorState extends State<Actor> with TickerProviderStateMixin {
  AnimationController? _lottieContoller;
  GifController? _gifController;
  TransparentVideoPlayerController? _layerController;
  VideoPlayerController? _videoPlayerController;
  bool isVideoPlayerInit = false;
  late bool visibleState;
  late final String actorName;
  ValueNotifier<bool>? _parentNotifier;
  bool _isListenerAttached = false;

  @override
  void initState() {
    if (widget.type.type == ActorType.lottieType) {
      _lottieContoller = AnimationController(vsync: this);
    } else if (widget.type.type == ActorType.gifType) {
      _gifController = GifController(vsync: this);
    } else if (widget.type.type == ActorType.webPType ||
        widget.type.type == ActorType.layerType) {
      _layerController = TransparentVideoPlayerController()
        ..initialize(widget.asset).then((_) {
          setState(() {
            isVideoPlayerInit = true;
          });
        });
    } else if (widget.type.type == ActorType.videoType) {
      _videoPlayerController = createVideoPlayer()
        ..loadAsset(
          widget.playAssets,
          widget.useNetwork ? VideoSourceType.network : VideoSourceType.asset,
        ).then((_) {
          setState(() {
            isVideoPlayerInit = true;
          });
        });
    }

    visibleState = widget.allowInitialVisibility;

    actorName = widget.name ?? hashCode.toString();
    super.initState();
  }

  void _onParentVisibleChanged() {
    // 부모의 visibleState가 변경되면 자신의 상태도 재평가
    setState(() {});
  }

  @override
  void dispose() {
    _lottieContoller?.dispose();
    _gifController?.dispose();
    _layerController?.dispose();
    _videoPlayerController?.dispose();

    // 부모 listener 제거
    _parentNotifier?.removeListener(_onParentVisibleChanged);

    widget.scenario.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext _) {
    final sceneModel = context.watch<SceneModel>();

    // 부모 MultiActor의 visibleState를 listen (한 번만)
    if (!_isListenerAttached && widget.isInMultiActor) {
      _parentNotifier = MultiActorInheritedNotifier.of(context);
      _parentNotifier?.addListener(_onParentVisibleChanged);
      _isListenerAttached = true;
    }

    return ChangeNotifierProvider(
      create: (context) {
        // collider Widget에서 충돌 데이터 추출
        final colliderShape = widget.collider?.colliderShape;

        final actorModel = ActorModel(
          controller: widget.scenario,
          initialPosition: widget.initialPosition,
          tickerProvider: this,
          actorName: actorName,
          collider: colliderShape,
        )..isChildTransparent = widget.isChildTransparent;

        /// 순서가 있는 Scene의 경우 순서대로 actor를 꺼내기 위해
        /// LinkedHashMap에 actor push
        if (!widget.isInMultiActor) {
          sceneModel.addActor(actorModel);
        }

        return actorModel;
      },
      builder: (context, _) {
        final actorModel = context.watch<ActorModel>();

        if (widget.scenario.needInitialized) {
          sceneModel.registActorInfo(
            ActorInfo(
              name: actorName,
              // target: widget.target,
              context: context,
              controller: widget.scenario,
              model: actorModel,
            ),
          );

          widget.scenario.initialize(
            context,
            getController(context),
            allowInitialActing: widget.allowInitialActing,
            allowContinueActing: widget.allowContinueActing,
            isInMultiActor: widget.isInMultiActor,
          );

          // if (widget.type != _ActorType.video) {
          /// video 타입의 Actor의 경우 Actor에 삽입된
          /// videoController가 initialized 된 후에 actorBuildCallback을 실행해야
          /// videoPlayerController와 연관된 player가 정상 동작 할 수 있음
          // executeActorBuildCallback(actorModel);
          // }
        }
        setVisibleState(actorModel);

        // print(
        //     'NAME : ${actorModel.actorName} / RESULT :: $visibleState /// isScenarioDone :: ${actorModel.isScenarioDone} / allowContinueVisibility :: ${widget.allowContinueVisibility} / isVisibleByOrder :: ${actorModel.isVisibleByOrder}');
        // print(
        //     '${actorModel.actorName} :: (${actorModel.currentPosition.dx * sceneModel.scaleX}, ${actorModel.currentPosition.dy * sceneModel.scaleY}), W : ${_getActorWidth(sceneModel)} / H : ${_getActorHeight(sceneModel)}');
        return Visibility(
          visible: visibleState,
          child: Positioned(
            left: actorModel.currentPosition.dx * sceneModel.scaleX,
            top: actorModel.currentPosition.dy * sceneModel.scaleY,
            child: Transform(
              alignment: widget.align,
              transform: Matrix4.identity()
                ..rotateX(
                  (actorModel.xDegree + widget.xAxisCorrection) * math.pi / 180,
                )
                ..rotateY(
                  (actorModel.yDegree + widget.yAxisCorrection) * math.pi / 180,
                )
                ..rotateZ(
                  (actorModel.zDegree + widget.zAxisCorrection) * math.pi / 180,
                )
                ..scale(
                  widget.initialScale + actorModel.scale,
                ),
              child: RawGestureDetector(
                gestures: widget.scenario.gestures,
                child: SizedBox(
                  height: widget.isExpand
                      ? sceneModel.videoSceneFullSize.height
                      : _getActorHeight(sceneModel),
                  width: widget.isExpand
                      ? sceneModel.videoSceneFullSize.width
                      : _getActorWidth(sceneModel),
                  child: Stack(
                    children: [
                      Opacity(
                        opacity: actorModel.isChildTransparent
                            ? 0 //(안보임)
                            : 1 //(보임)
                        ,
                        child: _childBuilder(sceneModel) ??
                            const SizedBox.shrink(),
                      ),
                      widget.collider ?? const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  dynamic getController(BuildContext context) {
    final sceneModel = context.watch<SceneModel>();

    if (widget.type.type == ActorType.normalType ||
        widget.type.type == ActorType.imageType) {
      return null;
    }

    if (widget.type.type == ActorType.lottieType) return _lottieContoller;

    if (widget.type.type == ActorType.gifType) return _gifController;

    if (widget.type.type == ActorType.webPType ||
        widget.type.type == ActorType.layerType) {
      return _layerController;
    }

    if (widget.type.type == ActorType.videoType) return _videoPlayerController;

    if (widget.type.type == ActorType.videoControlType) {
      final layerContoller =
          sceneModel.videoPlayerConrollerMap[widget.scenario.layerId];

      return layerContoller ?? sceneModel.videoPlayerController;
    }

    if (widget.type.type == ActorType.layerControlType) {
      final layerController = sceneModel
          .transparentVideoPlayerConrollerMap[widget.scenario.layerId];

      return layerController;
    }
  }

  Widget? _childBuilder(SceneModel sceneModel) {
    return widget.type.type == ActorType.normalType
        ? widget.child
        : widget.type.type == ActorType.imageType
            ? Image.asset(
                widget.asset,
                height: _getActorHeight(sceneModel),
                width: _getActorWidth(sceneModel),
                fit: BoxFit.fill,
              )
            : widget.type.type == ActorType.lottieType
                ? Lottie.asset(
                    widget.asset,
                    height: _getActorHeight(sceneModel),
                    width: _getActorWidth(sceneModel),
                    animate: false,
                    controller: _lottieContoller,
                  )
                : widget.type.type == ActorType.gifType
                    ? Gif(
                        fit: BoxFit.cover,
                        image: AssetImage(widget.asset),
                        controller: _gifController,
                        onFetchCompleted: () {
                          widget.scenario.actorBuildCallback?.call();
                        },
                      )
                    : widget.type.type == ActorType.layerType
                        ? TransparentVideoPlayer(
                            player: _layerController!,
                            width: _getActorWidth(sceneModel),
                            height: _getActorHeight(sceneModel),
                          )
                        : widget.type.type == ActorType.videoType
                            ? _videoPlayerController?.videoPlayer()
                            : widget.type.type == ActorType.videoControlType
                                ? Container(
                                    height: widget.isExpand
                                        ? sceneModel.videoSceneFullSize.height
                                        : _getActorHeight(sceneModel),
                                    width: widget.isExpand
                                        ? sceneModel.videoSceneFullSize.width
                                        : _getActorWidth(sceneModel),
                                    color: widget.sectionColor,
                                    child: widget.child,
                                  )
                                : Container(
                                    height: widget.isExpand
                                        ? sceneModel.videoSceneFullSize.height
                                        : _getActorHeight(sceneModel),
                                    width: widget.isExpand
                                        ? sceneModel.videoSceneFullSize.width
                                        : _getActorWidth(sceneModel),
                                    color: widget.sectionColor,
                                  );
  }

  double? _getActorHeight(SceneModel sceneModel) {
    if (widget.type.type == ActorType.videoType && widget.height == null) {
      return widget.width! * 1 / _videoPlayerController!.aspectRatio;
    }

    return widget.height != null
        ? widget.height! * sceneModel.scaleY
        : widget.height;
  }

  double? _getActorWidth(SceneModel sceneModel) {
    if (widget.type.type == ActorType.videoType && widget.width == null) {
      return widget.height! * 1 / _videoPlayerController!.aspectRatio;
    }

    return widget.width != null
        ? widget.width! * sceneModel.scaleX
        : widget.width;
  }

  void setVisibleState(ActorModel actorModel) {
    final baseState = actorModel.isVisibleByOrder ||
        (actorModel.isScenarioDone
            ? widget.allowContinueVisibility
            : widget.allowInitialVisibility);

    // isInMultiActor이고 부모가 invisible이면 강제로 false
    final state = widget.isInMultiActor && _parentNotifier?.value == false
        ? false
        : baseState;

    if (visibleState != state || (visibleState && state)) {
      visibleState = state;
      if (visibleState && !widget.type.isAsyncType) {
        /// Video 타입의 경우 videoPlayerController가 init 된 후에 actorBuildCallback을 호출해야함
        /// 그렇지 않으면 ActorBuile start => VideoPlay 를 바로 하는 플로우에서
        /// video resource의 duration이 완전히 로드 되지 않아
        /// video 자동 재생 안되는 버그 발생함.
        /// (=> video의 from, to가 계산되지 않아 발생하는 문제)
        if ((widget.type.type == ActorType.videoType ||
                widget.type.type == ActorType.layerType) &&
            !isVideoPlayerInit) {
          return;
        }

        widget.scenario.actorBuildCallback?.call();
      }
    }
  }
}
