import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/models.dart';
import 'package:provider/provider.dart';

@SceneReflectable()
class Layer extends StatelessWidget {
  final String asset;
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
  final double? width;
  final double? height;

  const Layer({
    super.key,
    required this.asset,
    this.left,
    this.top,
    this.right,
    this.bottom,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    final sceneModel = context.watch<SceneModel>();

    return Positioned(
      left: left == null ? left : left! * sceneModel.scaleX,
      right: right == null ? right : right! * sceneModel.scaleX,
      top: top == null ? top : top! * sceneModel.scaleX,
      bottom: bottom == null ? bottom : bottom! * sceneModel.scaleX,
      child: Image.asset(
        asset,
        width: width == null ? width : width! * sceneModel.scaleX,
        height: height == null ? height : height! * sceneModel.scaleX,
      ),
    );
  }
}
