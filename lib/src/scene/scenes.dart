import 'package:reflectable/reflectable.dart';

export './background.dart';
export './scene.dart';
export './scene_demo.dart';
export './video.scene.dart';
export './webp_layer.dart';
export 'layer.scene.dart';

export 'scenes.reflectable.dart';

class SceneReflectable extends Reflectable {
  const SceneReflectable()
      : super(
            newInstanceCapability, invokingCapability, declarationsCapability);
}

const sceneReflectable = SceneReflectable();

void main(List<String> args) {}
