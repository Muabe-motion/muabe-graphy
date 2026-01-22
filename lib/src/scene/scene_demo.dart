import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';
import 'package:graphy/src/model/models.dart';
import 'package:provider/provider.dart';

/////////////////////////////////////////////
////////////홈페이지 데모용 Scene////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Scene////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Scene////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Scene////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Scene////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Scene////////////
/////////////////////////////////////////////
////////////////////////////////////////////////
////////////홈페이지 데모용 Scene////////////
/////////////////////////////////////////////
class SceneDemo extends StatefulWidget {
  final List<Widget> actors;
  final List<Background> background;
  final OnDoneScenarioCallback? onDoneScenario;
  final bool isSequencedScene;

  const SceneDemo({
    super.key,
    required this.actors,
    this.background = const [],
    this.onDoneScenario,
    this.isSequencedScene = false,
  });

  @override
  State<SceneDemo> createState() => _SceneDemoState();
}

class _SceneDemoState extends State<SceneDemo> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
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
          final SceneModel sceneModel = context.read<SceneModel>();
          for (final controller in sceneModel.actorControllers) {
            controller.connect(sceneModel.addPlayerToTargetModule);
          }
        });

        return child;
      },
      child: Center(
        child: Stack(
          fit: widget.background.isEmpty ? StackFit.expand : StackFit.loose,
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
    );
  }
}
