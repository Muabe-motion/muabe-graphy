// ignore_for_file: unreachable_from_main

import 'package:reflectable/reflectable.dart';

export './move_horizontal.role.dart';
export './move_vertical.role.dart';
export './role.dart';
export 'animation/grow_and_shrink.dart';
export 'animation/show.role.dart';
export 'animation/waddle.role.dart';
export 'play_gif.role.dart';
export 'play_lottie.role.dart';
export 'play_sound.role.dart';
export 'play_transparent_video.role.dart';
export 'play_video.role.dart';
export 'play_webp.role.dart';
export 'roles.reflectable.dart';
export 'rotate_horizontal.role.dart';
export 'show_child.role.dart';
// VideoPlayerInterface
export 'video/video_player.dart';
export 'video/video_player_interface.dart';

class RoleReflectable extends Reflectable {
  const RoleReflectable()
      : super(
          invokingCapability,
          newInstanceCapability,
          metadataCapability,
        );
}

class RoleControllerType {
  final String controllerType;
  const RoleControllerType(this.controllerType);
}

const roleReflectable = RoleReflectable();

void main(List<String> args) {}
