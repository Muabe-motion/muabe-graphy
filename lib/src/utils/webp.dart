import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/scene.model.dart';
import 'package:provider/provider.dart';

@Deprecated('deprecated')
class WebP extends StatelessWidget {
  final Actor actor;
  const WebP({
    required this.actor,
  });

  @override
  Widget build(BuildContext context) {
    final sceneModel = context.watch<SceneModel>();

    return ListenableBuilder(
      listenable: actor.scenario,
      builder: (_, __) {
        if (actor.scenario.needInitialized) {
          return const SizedBox.shrink();
        }

        final autostart = actor.scenario.actorReplaceableAsset == null
            ? (actor.autoStart ?? Autostart.no)
            : actor.scenario.actorAutoStart;

        return WebPAnimation(
          key: UniqueKey(),
          imagePath: actor.scenario.actorReplaceableAsset ?? actor.asset,
          controller: (actor.scenario as WebPScenarioController).webPController,
          autostart: autostart,
          // width: actor.layerInfo == null
          //     ? actor.layerInfo?.width
          //     : actor.layerInfo!.width! * sceneModel.scaleX,
          // height: actor.layerInfo == null
          //     ? actor.layerInfo?.height
          //     : actor.layerInfo!.height! * sceneModel.scaleY,
          // position: actor.layerInfo == null
          //     ? actor.layerInfo?.initialPosition
          //     : Offset(
          //         actor.layerInfo!.initialPosition!.dx * sceneModel.scaleX,
          //         actor.layerInfo!.initialPosition!.dy * sceneModel.scaleY,
          //       ),
          // duration:
          //     actor.scenario.actorReplaceableDuration ?? actor.layerDuration,
          // fps: actor.layerFPS,
          // useCache: false,
        );
      },
    );
  }
}
