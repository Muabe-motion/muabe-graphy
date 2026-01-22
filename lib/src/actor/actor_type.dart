enum _ActorType {
  normal,
  image,
  lottie,
  gif,
  webP,
  video,
  layer,
  videoControl,
  layerControl,
}

class ActorType {
  final _ActorType type;
  final bool isAsyncType;

  static _ActorType normalType = _ActorType.normal;
  static _ActorType lottieType = _ActorType.lottie;
  static _ActorType imageType = _ActorType.image;
  static _ActorType gifType = _ActorType.gif;
  static _ActorType webPType = _ActorType.webP;
  static _ActorType videoType = _ActorType.video;
  static _ActorType layerType = _ActorType.layer;
  static _ActorType videoControlType = _ActorType.videoControl;
  static _ActorType layerControlType = _ActorType.layerControl;

  factory ActorType() =>
      ActorType._(type: _ActorType.normal, isAsyncType: false);

  factory ActorType.image() =>
      ActorType._(type: _ActorType.image, isAsyncType: true);
  factory ActorType.lottie() =>
      ActorType._(type: _ActorType.lottie, isAsyncType: false);
  factory ActorType.gif() =>
      ActorType._(type: _ActorType.gif, isAsyncType: true);
  factory ActorType.webP() =>
      ActorType._(type: _ActorType.webP, isAsyncType: true);
  factory ActorType.video() =>
      ActorType._(type: _ActorType.video, isAsyncType: false);
  factory ActorType.layer() =>
      ActorType._(type: _ActorType.layer, isAsyncType: false);
  factory ActorType.videoControl() =>
      ActorType._(type: _ActorType.videoControl, isAsyncType: false);
  factory ActorType.layerControl() =>
      ActorType._(type: _ActorType.layerControl, isAsyncType: false);

  ActorType._({required this.type, required this.isAsyncType});
}
