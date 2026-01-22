import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:gif/gif.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/actor/actor_info.dart';
import 'package:graphy/src/model/models.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

enum _ActorType {
  normal,
  lottie,
  gif,
  video,
  videoControl,
}

/////////////////////////////////////////////
////////////홈페이지 데모용 Actor////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Actor////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Actor////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Actor////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Actor////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Actor////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Actor////////////
/////////////////////////////////////////////
class ActorDemo extends StatefulWidget {
  final _ActorType type;
  final String? name;
  final List<String>? target;
  final Offset initialPosition;
  final double initialScale;
  final ScenarioController scenario;
  final Widget child;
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
  final double? horizontalPx;
  final double? verticalPx;
  final double? borderRadius;

  /// VideoScene에 사용되는 Actor의 경우에 true로 설정하여
  /// video 전체를 덮는 Actor로 만들 수 있음
  /// 이 경우 width, height는 무시함
  final bool isExpand;
  //
  final bool allowInitialActing;
  final bool allowInitialVisibility;
  final bool allowContinueActing;
  final bool allowContinueVisibility;

  const ActorDemo({
    super.key,
    required this.scenario,
    required this.child,
    this.name,
    this.target,
    this.initialPosition = Offset.zero,
    this.initialScale = 1,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0,
    this.yAxisCorrection = 0,
    this.zAxisCorrection = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.horizontalPx = 24.5,
    this.verticalPx = 21.6,
    this.borderRadius = 60,
  })  : asset = '',
        playAssets = const [],
        sectionColor = null,
        type = _ActorType.normal,
        isExpand = false;

  ActorDemo.lottie({
    super.key,
    required this.scenario,
    required this.asset,
    this.name,
    this.target,
    this.initialPosition = Offset.zero,
    this.initialScale = 1,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0,
    this.yAxisCorrection = 0,
    this.zAxisCorrection = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.horizontalPx = 24.5,
    this.verticalPx = 21.6,
    this.borderRadius = 60,
  })  : child = Container(),
        playAssets = const [],
        sectionColor = null,
        type = _ActorType.lottie,
        isExpand = false;

  ActorDemo.gif({
    super.key,
    required this.scenario,
    required this.asset,
    this.name,
    this.target,
    this.initialPosition = Offset.zero,
    this.initialScale = 1,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0,
    this.yAxisCorrection = 0,
    this.zAxisCorrection = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.horizontalPx = 24.5,
    this.verticalPx = 21.6,
    this.borderRadius = 60,
  })  : child = Container(),
        playAssets = const [],
        sectionColor = null,
        type = _ActorType.gif,
        isExpand = false;

  ActorDemo.video({
    super.key,
    required this.scenario,
    required this.playAssets,
    this.name,
    this.target,
    this.initialPosition = Offset.zero,
    this.initialScale = 1,
    this.align = Alignment.center,
    this.height,
    this.width,
    this.xAxisCorrection = 0,
    this.yAxisCorrection = 0,
    this.zAxisCorrection = 0,
    this.scaleX = 1,
    this.scaleY = 1,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.horizontalPx = 24.5,
    this.verticalPx = 21.6,
    this.borderRadius = 60,
  })  : asset = '',
        child = Container(),
        sectionColor = null,
        type = _ActorType.video,
        isExpand = false;

  ActorDemo.videoContol({
    required this.scenario,
    this.name,
    this.target,
    this.height,
    this.width,
    required this.initialPosition,
    this.initialScale = 1,
    this.sectionColor = Colors.transparent,
    this.scaleX = 1,
    this.scaleY = 1,
    this.isExpand = false,
    this.allowInitialActing = true,
    this.allowInitialVisibility = true,
    this.allowContinueActing = true,
    this.allowContinueVisibility = true,
    this.horizontalPx = 24.5,
    this.verticalPx = 21.6,
    this.borderRadius = 60,
  })  : child = Container(),
        asset = '',
        playAssets = [],
        xAxisCorrection = 0,
        yAxisCorrection = 0,
        zAxisCorrection = 0,
        align = Alignment.center,
        type = _ActorType.videoControl;

  @override
  State<ActorDemo> createState() => ActorDemoState();
}

class ActorDemoState extends State<ActorDemo> with TickerProviderStateMixin {
  AnimationController? _lottieContoller;
  GifController? _gifController;
  VideoPlayerController? _videoPlayerController;
  late bool visibleState;
  late final String actorName;

  @override
  void initState() {
    if (widget.type == _ActorType.lottie) {
      _lottieContoller = AnimationController(vsync: this);
    } else if (widget.type == _ActorType.gif) {
      _gifController = GifController(vsync: this);
    } else if (widget.type == _ActorType.video) {
      _videoPlayerController = createVideoPlayer()
        ..loadAsset(
          widget.playAssets,
          VideoSourceType.asset,
        ).then((_) {
          setState(() {});
        });

      // _videoPlayerController = VideoPlayerController.networkUrl(
      //   Uri.parse(widget.asset),
      // )..initialize().then((_) {
      //     setState(() {});
      //   });
    }

    visibleState = widget.allowInitialVisibility;

    actorName = widget.name ?? hashCode.toString();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();

    _lottieContoller?.dispose();
    _gifController?.dispose();
    _videoPlayerController?.dispose();
  }

  @override
  Widget build(BuildContext _) {
    final sceneModel = context.watch<SceneModel>();

    return ChangeNotifierProvider(
      create: (context) {
        final actorModel = ActorModel(
          controller: widget.scenario,
          initialPosition: widget.initialPosition,
          tickerProvider: this,
          actorName: actorName,
        );

        /// 순서가 있는 Scene의 경우 순서대로 actor를 꺼내기 위해
        /// LinkedHashMap에 actor push
        sceneModel.addActor(actorModel);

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
            widget.type == _ActorType.normal
                ? null
                : widget.type == _ActorType.lottie
                    ? _lottieContoller
                    : widget.type == _ActorType.gif
                        ? _gifController
                        : widget.type == _ActorType.video
                            ? _videoPlayerController
                            : sceneModel.videoPlayerController,
            allowInitialActing: widget.allowInitialActing,
            allowContinueActing: widget.allowContinueActing,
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

        return Visibility(
          visible: visibleState,
          child: Positioned(
            left: actorModel.currentPosition.dx * sceneModel.scaleX,
            top: actorModel.currentPosition.dy * sceneModel.scaleY,
            child: ClipPath(
              clipper: widget.name == 'demo'
                  ? RoundedEdgeTrimClipper(
                      horizontalPx: widget.horizontalPx ?? 0,
                      verticalPx: widget.verticalPx ?? 0,
                      borderRadius:
                          BorderRadius.circular(widget.borderRadius ?? 0),
                    )
                  : RoundedEdgeTrimClipper(
                      horizontalPx: 0,
                      verticalPx: 0,
                      borderRadius: BorderRadius.circular(0)),
              clipBehavior: Clip.hardEdge,
              child: Container(
                clipBehavior: Clip.hardEdge,
                decoration: const BoxDecoration(),
                child: Transform(
                  alignment: widget.align,
                  transform: Matrix4.identity()
                    ..rotateX(
                      (actorModel.xDegree + widget.xAxisCorrection) *
                          math.pi /
                          180,
                    )
                    ..rotateY(
                      (actorModel.yDegree + widget.yAxisCorrection) *
                          math.pi /
                          180,
                    )
                    ..rotateZ(
                      (actorModel.zDegree + widget.zAxisCorrection) *
                          math.pi /
                          180,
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
                      child: widget.type == _ActorType.normal
                          ? widget.child
                          : widget.type == _ActorType.lottie
                              ? Lottie.asset(
                                  widget.asset,
                                  height: _getActorHeight(sceneModel),
                                  width: _getActorWidth(sceneModel),
                                  animate: false,
                                  controller: _lottieContoller,
                                )
                              : widget.type == _ActorType.gif
                                  ? Gif(
                                      fit: BoxFit.cover,
                                      image: AssetImage(widget.asset),
                                      controller: _gifController,
                                    )
                                  : widget.type == _ActorType.video
                                      ? _videoPlayerController?.videoPlayer()
                                      : Container(
                                          height: widget.isExpand
                                              ? sceneModel
                                                  .videoSceneFullSize.height
                                              : _getActorHeight(sceneModel),
                                          width: widget.isExpand
                                              ? sceneModel
                                                  .videoSceneFullSize.width
                                              : _getActorWidth(sceneModel),
                                          color: widget.sectionColor,
                                        ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  double? _getActorHeight(SceneModel sceneModel) {
    if (widget.type == _ActorType.video && widget.height == null) {
      return widget.width! * 1 / _videoPlayerController!.aspectRatio;
    }

    return widget.height != null
        ? widget.height! * sceneModel.scaleY
        : widget.height;
  }

  double? _getActorWidth(SceneModel sceneModel) {
    if (widget.type == _ActorType.video && widget.width == null) {
      return widget.height! * 1 / _videoPlayerController!.aspectRatio;
    }

    return widget.width != null
        ? widget.width! * sceneModel.scaleX
        : widget.width;
  }

  void setVisibleState(ActorModel actorModel) {
    final state = actorModel.isVisibleByOrder ||
        (actorModel.isScenarioDone
            ? widget.allowContinueVisibility
            : widget.allowInitialVisibility);

    if (visibleState != state) {
      visibleState = state;
      if (visibleState) {
        widget.scenario.actorBuildCallback?.call();
      }
    }
  }
}

class RoundedEdgeTrimClipper extends CustomClipper<Path> {
  final double verticalPx;
  final double horizontalPx;
  final BorderRadius borderRadius;

  RoundedEdgeTrimClipper({
    required this.verticalPx,
    required this.horizontalPx,
    required this.borderRadius,
  });

  @override
  Path getClip(Size size) {
    final rect = Rect.fromLTWH(
      horizontalPx,
      verticalPx,
      size.width - 2 * horizontalPx,
      size.height - 2 * verticalPx,
    );
    final rrect = borderRadius.toRRect(rect);
    return Path()..addRRect(rrect);
  }

  @override
  bool shouldReclip(covariant RoundedEdgeTrimClipper oldClipper) {
    return oldClipper.verticalPx != verticalPx ||
        oldClipper.horizontalPx != horizontalPx ||
        oldClipper.borderRadius != borderRadius;
  }
}
