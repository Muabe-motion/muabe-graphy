import 'package:flutter/material.dart';
import 'package:graphy/src/model/models.dart';
import 'package:graphy/src/scene/scenes.dart';
import 'package:provider/provider.dart';

@SceneReflectable()
class Scene extends StatefulWidget {
  final List<Widget> actors;
  final List<Background> background;
  final OnDoneScenarioCallback? onDoneScenario;
  final bool isSequencedScene;
  final Size? originSize;

  const Scene({
    super.key,
    required this.actors,
    this.background = const <Background>[],
    this.onDoneScenario,
    this.isSequencedScene = false,
    this.originSize,
  });

  @override
  State<Scene> createState() => _SceneState();
}

class _SceneState extends State<Scene> with WidgetsBindingObserver {
  final sceneKey = GlobalKey();
  late SceneModel sceneModel;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeMetrics() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.originSize != null) {
        _calculateShirinkageRate();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => SceneModel(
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
          sceneModel = context.read<SceneModel>();
          for (final controller in sceneModel.actorControllers) {
            controller.connect(sceneModel.addPlayerToTargetModule);
          }
          if (widget.originSize != null) {
            _calculateShirinkageRate();
          }
        });

        return child;
      },
      child: Center(
        child: widget.originSize == null
            ? Stack(
                fit: widget.background.isEmpty
                    ? StackFit.expand
                    : StackFit.loose,
                children: [
                  if (widget.background.isNotEmpty)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: widget.background,
                    )
                  else
                    const SizedBox.shrink(),
                  ...widget.actors,
                ],
              )
            : AspectRatio(
                aspectRatio: widget.originSize!.aspectRatio,
                key: sceneKey,
                child: Stack(
                  fit: widget.background.isEmpty
                      ? StackFit.expand
                      : StackFit.loose,
                  children: [
                    if (widget.background.isNotEmpty)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: widget.background,
                      )
                    else
                      const SizedBox.shrink(),
                    ...widget.actors,
                  ],
                ),
              ),
      ),
    );
  }

  void _calculateShirinkageRate() {
    final box = sceneKey.currentContext?.findRenderObject() as RenderBox?;

    if (box != null) {
      sceneModel.setVideoSceneSize(box.size);
      sceneModel.changeScale(
        widget.originSize == Size.zero
            ? 1
            : box.size.width / widget.originSize!.width,
        widget.originSize == Size.zero
            ? 1
            : box.size.height / widget.originSize!.height,
      );
    }
  }
}
