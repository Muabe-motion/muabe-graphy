import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

abstract class VideoPlayerController<T extends Widget> {
  Duration get position;

  Duration get duration;

  bool get isReady;

  bool get isTransitioning;

  double get aspectRatio;

  Size get size;

  List<String> playList = [];

  Future<void> loadAsset(List<String> playList, VideoSourceType type);

  T videoPlayer();

  Future<void> play();

  Future<void> pause();

  Future<void> seekTo(Duration position);

  Future<void> dispose();

  void addListener(VoidCallback listener);

  void removeListener(VoidCallback listener);

  void handleAppLifecycleState(AppLifecycleState state);

  Future<void> changeAsset(String assetPath);

  ValueNotifier<dynamic> get controllerNotifier;

  String id = '';
}
