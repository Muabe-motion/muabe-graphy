// ignore_for_file: override_on_non_overriding_member

import 'package:graphy_pose_detector_web/pose_detector.dart';
import 'package:quark/core/management/consume_controller.dart';
import 'package:quark/muabe_quark.dart';

class PoseResultAction extends ActionPlugin<PoseResult> {
  PoseResultAction(super.value, {super.actionID});

  @override
  Comparison compare(ActionPlugin<PoseResult> action) {
    return Comparison(
      value == action.value,
      value.landmarks.first.visibility >
          action.value.landmarks.first.visibility,
      value.landmarks.first.visibility <
          action.value.landmarks.first.visibility,
    );
  }

  @override
  PoseResultAction minus(ActionPlugin<PoseResult> action) {
    return PoseResultAction(action.value);
  }

  @override
  PoseResultAction plus(ActionPlugin<PoseResult> action) {
    return PoseResultAction(action.value);
  }
}
