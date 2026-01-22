// ignore_for_file: avoid_setters_without_getters

part of './collector_manager.dart';

/// TODO
/// 같은 계열의 Role일 경우 파라미터 옵션을 통해 재사용이 가능할지도?
/// ex)
/// moveHorizontal -> addRole(MoveRole(Offset.x));
/// moveVertical -> addRole(MoveRole(Offset.Y));
/// => 다시 보니 이런식으로 할 수 있는게 몇개나 있을까 싶기도하고.
/// 근데 뭐 일단 오케

class Roles<T> extends Collector<Role<Behavior<T>, dynamic>>
    with CollectorManager<Role<Behavior<T>, dynamic>, Roles<T>> {
  final ScenarioController? _controller;

  Roles([this._controller]) {
    if (T == dynamic) {
      throw ArgumentError(
        'The Generic Type T for the Roles class must be specified.',
      );
    }
  }

  @override
  Roles<T> addCollection(Role<Behavior<T>, dynamic> value) {
    _add(value);

    return this;
  }

  Sign<T>? _sign;
  set sign(Sign<T> sign) => _sign = sign;

  Scenario generate() {
    if (_sign == null) {
      throw ArgumentError(
        'Do not call the generate method directly through an instance of Roles.',
      );
    }

    if (_controller == null) {
      throw ArgumentError(
        'To call the generate method correctly, you must pass an instance of ScenarioController as a parameter when calling the constructor of the Roles class.',
      );
    }

    return _controller.generate(_sign!, toList());
  }
}

extension DoubleRolesExtension on Roles<double> {
  Roles<double> moveHorizontal() => addCollection(
        MoveHorizontalRole(),
      );

  Roles<double> moveVertical() => addCollection(
        MoveVerticalRole(),
      );

  Roles<double> rotateHorizontal({
    double? maxDegree,
  }) =>
      addCollection(
        RotateHorizontal(
          maxDegree: maxDegree,
        ),
      );

  Roles<double> playGif(
    GifController gifController, {
    required double start,
    required double end,
  }) {
    return addCollection(
      PlayGif(
        gifController,
        start: start,
        end: end,
      ),
    );
  }

  @Deprecated('WebP 제거 예정')
  Roles<double> playWebP(
    WebPController webPController, {
    required double start,
    required double end,
  }) {
    return addCollection(
      PlayWeP(
        webPController,
        start: start,
        end: end,
      ),
    );
  }

  Roles<double> playLottie(
    AnimationController lottieController, {
    required double loopSize,
  }) =>
      addCollection(
        PlayLottie(
          lottieController,
          loopSize: loopSize,
        ),
      );

  /// double 타입의 video play role
  ///
  /// Scenario 생성시 입력하는 min, max 값을 기반으로 비율을 계산하여 비디오 재생 시점을 이동
  Roles<double> playVideo(
    VideoPlayerController videoController, {
    double? from,
    double? to,
    String id = '',
  }) {
    return addCollection(
      PlayVideo(
        videoController,
        id: id,
        from: from ?? 0,
        to: to,
      ),
    );
  }

  /// TransparentVideo
  Roles<double> playTransparentVideo(
    TransparentVideoPlayerController controller, {
    double? from,
    double? to,
  }) {
    return addCollection(
      PlayTransparentVideo(
        controller,
        from: from ?? 0,
        to: to,
      ),
    );
  }
}

extension EventStateRolesExtension on Roles<EventStateInfo> {
  Roles<EventStateInfo> waddle({
    required List<double> routine,
    required double start,
    Duration? duration,
    EventState? on,
    EventState? off,
  }) {
    return addCollection(
      WaddleRole(
        routine: routine,
        start: start,
        duration: duration,
        on: on,
        off: off,
      ),
    );
  }

  Roles<EventStateInfo> show({
    required EventState trigger,
    required Curve curve,
  }) {
    return addCollection(
      ShowRole(
        trigger: trigger,
        curve: curve,
      ),
    );
  }

  Roles<EventStateInfo> growAndShrink({
    Duration? duration,
    required EventState trigger,
    required Curve curve,
    double start = 0,
    double end = 1,
  }) {
    return addCollection(
      GrowAndShrink(
        duration: duration,
        trigger: trigger,
        curve: curve,
        start: start,
        end: end,
      ),
    );
  }

  /// EventState에 따라 from 부터 to 까지 비디오 재생
  Roles<EventStateInfo> playVideo(
    VideoPlayerController videoController, {
    double? from,
    double? to,
    required EventState state,
    String id = '',
    bool loop = false,
  }) {
    return addCollection(
      PlayVideoEventState(
        videoController,
        id: id,
        from: from,
        to: to,
        loop: loop,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> seekVideo(
    VideoPlayerController videoController, {
    double to = 0,
    required EventState state,
    String id = '',
  }) {
    return addCollection(
      SeekVideo(
        videoController,
        id: id,
        to: to,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> stopVideo(
    VideoPlayerController videoController, {
    required EventState state,
  }) {
    return addCollection(
      StopVideoEventState(
        videoController,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> changeVideo(
    VideoPlayerController videoController, {
    required String asset,
    String id = '',
    double? from,
    double? to,
    bool loop = false,
    bool autoStart = true,
    required EventState state,
  }) {
    return addCollection(
      ChangeVideo(
        videoController,
        id: id,
        asset: asset,
        from: from,
        to: to,
        loop: loop,
        autoStart: autoStart,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> changeVideoIndex(
    VideoPlayerController videoController, {
    required int index,
    String id = '',
    double? from,
    double? to,
    bool loop = false,
    bool autoStart = true,
    required EventState state,
  }) {
    return addCollection(
      ChangeVideoIndex(
        videoController,
        id: id,
        index: index,
        from: from,
        to: to,
        loop: loop,
        autoStart: autoStart,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> playVideoBack(
    VideoPlayerController videoController, {
    required EventState state,
    double offset = 0,
  }) {
    return addCollection(
      PlayVideoBackEventState(videoController, state: state, offset: offset),
    );
  }

  Roles<EventStateInfo> playGifLoop(
    GifController gifController, {
    double autoPlayFrom = 0,
    double autoPlayTo = 1,
    double? loopFrom,
    double? loopTo,
    required EventState state,
  }) {
    return addCollection(
      PlayGifLoop(
        gifController,
        autoPlayFrom: autoPlayFrom,
        autoPlayTo: autoPlayTo,
        loopFrom: loopFrom ?? autoPlayFrom,
        loopTo: loopTo ?? autoPlayTo,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> stopGif(
    GifController gifController, {
    required EventState state,
  }) {
    return addCollection(
      StopGif(
        gifController,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> playGif(
    GifController gifController, {
    required EventState state,
  }) {
    return addCollection(
      PlayGifEventState(
        gifController,
        state: state,
      ),
    );
  }

  @Deprecated('WebP 제거 예정')
  Roles<EventStateInfo> playWebP(WebPController webPController,
      {Autostart autoStart = Autostart.once}) {
    return addCollection(
      PlayWebPEventState(
        webPController,
        autoStart: autoStart,
      ),
    );
  }

  @Deprecated('WebP 제거 예정')
  Roles<EventStateInfo> changeWebPAsset(
    WebPController webPController, {
    String? asset,
    Autostart autoStart = Autostart.no,
    Duration? duration,
    EventStateInfo? state,
    String Function(double priority)? assetSelector,
  }) {
    return addCollection(
      ChageWepPAsset(
        webPController,
        asset: asset,
        autostart: autoStart,
        duration: duration,
        state: state,
        assetSelector: assetSelector,
      ),
    );
  }

  Roles<EventStateInfo> playSound({
    required String id,
    required String asset,
    required EventState state,
    bool loop = false,
    Duration fadeInDuration = Duration.zero,
    Duration fadeOutDuration = Duration.zero,
    double initialVolume = 1.0,
    Duration? startPosition,
  }) {
    return addCollection(
      PlaySound(
        id: id,
        asset: asset,
        state: state,
        loop: loop,
        fadeInDuration: fadeInDuration,
        fadeOutDuration: fadeOutDuration,
        initialVolume: initialVolume,
        startPosition: startPosition,
      ),
    );
  }

  Roles<EventStateInfo> stopSound({
    required String id,
    required EventState state,
    Duration fadeOutDuration = Duration.zero,
  }) {
    return addCollection(
      StopSound(
        id: id,
        state: state,
        fadeOutDuration: fadeOutDuration,
      ),
    );
  }

  Roles<EventStateInfo> changeVolume({
    required String id,
    required EventState state,
    required double volume,
    Duration fadeDuration = Duration.zero,
  }) {
    return addCollection(
      VolumeControl(
        id: id,
        state: state,
        volume: volume,
        fadeDuration: fadeDuration,
      ),
    );
  }

  /// TransparentVideo
  Roles<EventStateInfo> playTransparentVideo(
    TransparentVideoPlayerController controller, {
    double? from,
    double? to,
    bool loop = false,
    required EventState state,
  }) {
    return addCollection(
      PlayTransparentVideoEventState(
        controller,
        from: from,
        to: to,
        loop: loop,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> stopTransparentVideo(
    TransparentVideoPlayerController controller, {
    required EventState state,
  }) {
    return addCollection(
      StopTransparentVideoEventState(
        controller,
        state: state,
      ),
    );
  }

  Roles<EventStateInfo> showChild({
    required EventState state,
  }) {
    return addCollection(
      ShowChild(state: state),
    );
  }

  Roles<EventStateInfo> rotateHorizontal({
    required double start,
    required double end,
    required EventState state,
    Duration? duration,
  }) =>
      addCollection(
        RotateHorizontalEventStateInfo(
          start: start,
          end: end,
          state: state,
          duration: duration,
        ),
      );
}
