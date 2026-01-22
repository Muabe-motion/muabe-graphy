import 'package:flutter/material.dart';
import 'package:graphy/src/model/models.dart';
import 'package:graphy/src/utils/utils.dart';
import 'package:provider/provider.dart';

class WebPLayer extends StatefulWidget {
  final String asset;
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
  final double? width;
  final double? height;
  final Autostart autostart;

  const WebPLayer({
    super.key,
    required this.asset,
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.width,
    this.height,
    this.autostart = Autostart.loop,
  });

  @override
  State<WebPLayer> createState() => _WebPLayerState();
}

class _WebPLayerState extends State<WebPLayer>
    with SingleTickerProviderStateMixin {
  WebPController? controller;

  @override
  void initState() {
    super.initState();

    controller = WebPController();
  }

  @override
  Widget build(BuildContext context) {
    final sceneModel = context.watch<SceneModel>();

    return Positioned(
        left: widget.left == null
            ? widget.left
            : widget.left! * sceneModel.scaleX,
        right: widget.right == null
            ? widget.right
            : widget.right! * sceneModel.scaleX,
        top: widget.top == null ? widget.top : widget.top! * sceneModel.scaleX,
        bottom: widget.bottom == null
            ? widget.bottom
            : widget.bottom! * sceneModel.scaleX,
        child: WebPAnimation(
          imagePath: widget.asset,
          controller: controller!,
          // autostart: widget.autostart,
          width: widget.width == null
              ? widget.width
              : widget.width! * sceneModel.scaleX,
          // height: widget.height == null
          //     ? widget.height
          //     : widget.height! * sceneModel.scaleX,
        ));
  }
}
