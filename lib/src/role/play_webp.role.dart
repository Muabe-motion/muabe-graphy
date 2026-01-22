import 'package:graphy/graphy.dart';
import 'package:graphy/src/quark/behavior/behavior.dart';

class PlayWeP extends Role<DoubleBehavior, double> {
  final WebPController controller;
  final double start;
  final double end;

  PlayWeP(
    this.controller, {
    required this.start,
    required this.end,
  });

  @override
  void role(double value) {
    final distance = module.maxBehavior.value as double;
    final double val = value / distance * (end - start) + start;
    controller.seek((controller.frameCount * val).round());
  }
}

class PlayWebPEventState extends Role<EventStateBehavior, EventStateInfo> {
  final WebPController controller;
  final Autostart autoStart;

  PlayWebPEventState(this.controller, {required this.autoStart});

  @override
  void role(EventStateInfo value) {
    if (autoStart == Autostart.loop) {
      controller.repeat();
    } else if (autoStart == Autostart.once) {
      /// AnimationControllerDetector에서 controller.status 가 complete 상태일때를 detection함
      /// controller.forward 메소드 실행이 완료되면 animation 실행이 완료되어 complete 상태로 바뀌고
      /// 이를 detecting 하여 콜백을 실행하는 방식.
      ///
      /// 그런데 사용자가 모션을 통해 이미 contoller의 value를 1 인 상태로 만든 후
      /// controller.forward가 실행되면 이미 controller.status가 complete 상태이기 때문에 detector의
      /// 콜백이 동작하지 않음
      /// ex) 드래그로 max 까지 움직여 webP 이미지 재생이 끝난 상태로 아래 로직이 실행될 경우
      ///
      /// 따라서 강제로 status 변경을 발생시키기 위해 아래 reverse 후 forward 메소드 실행하는 로직실행

      if (controller.currentIndex == controller.frameCount - 1) {
        controller
          ..reverse()
          ..play();
      } else {
        controller.play();
      }
    }
  }
}

class ChageWepPAsset extends Role<EventStateBehavior, EventStateInfo> {
  final WebPController controller;
  final String? asset;
  final Autostart autostart;
  final Duration? duration;
  final EventStateInfo? state;
  final String Function(double priority)? assetSelector;

  ChageWepPAsset(
    this.controller, {
    this.asset,
    required this.autostart,
    this.duration,
    this.state,
    this.assetSelector,
  });

  @override
  void role(EventStateInfo value) {
    if (state == null || value == state) {
      final priority =
          connectedPriority ?? actor.controller.quark.combination.priority;

      actor.controller.changeActorAsset(
        assetSelector?.call(priority) ?? asset ?? '',
        autostart,
        duration,
      );
    }
  }
}
