# Graphy

<p align="center">
  <strong>Interactive Motion Framework for Flutter</strong>
</p>

<p align="center">
  A declarative framework for building interactive animations that respond to user gestures, sensors, and events.
</p>

---

## Overview

Graphy is a Flutter framework that enables developers to create rich, interactive motion graphics with minimal code. It provides a declarative API to connect user inputs (gestures, sensors) to visual outputs (animations, transformations) through a powerful pipeline architecture.

### Key Features

- **Declarative Scenario System**: Define complex interactions with a simple, chainable API
- **Multiple Animation Sources**: Support for Lottie, GIF, WebP, Video, and Transparent Video
- **Rich Input Detection**: Handle touch gestures, accelerometer, sound, pose detection, light sensors, and collision events
- **Composable Architecture**: Combine multiple scenarios with `and`, `or`, and `next` operators
- **Actor-based Model**: Organize your scene with independent, reusable actors
- **Video Scene Support**: Sync multiple actors with video playback using `VideoScene` and `LayerScene`

## Installation

Add Graphy to your `pubspec.yaml`:

```yaml
dependencies:
  graphy:
    git:
      url: https://github.com/anthropics/muabe-graphy.git
```

Then run:

```bash
flutter pub get
```

## Quick Start

### Basic Setup

Initialize the reflectable system in your `main.dart`:

```dart
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

void main() {
  runApp(const MyApp());
  
  // Initialize reflectable system
  initializeReflectable();
  initializeReflectableRoles();
  initializeReflectableCombine();
  initializeReflectableActor();
  initializeReflectableScene();
  initializeReflectableDetector();
}
```

### Creating Your First Interactive Scene

```dart
import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class MyInteractiveScreen extends StatelessWidget {
  final scenario = MyScenario();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Scene(
        actors: [
          Actor(
            scenario: scenario,
            child: Container(
              width: 100,
              height: 100,
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }
}

class MyScenario extends ScenarioController {
  @override
  Scenario create() {
    // Detect horizontal drag and move actor horizontally
    final sign = dragGestureDetector.move.delta().toDouble.getX;
    final roles = Roles<double>().moveHorizontal().toList();

    return custom<double>(
      [sign],
      roles,
      min: 0,
      max: 300,
    );
  }
}
```

## Core Concepts

### Architecture

```
Scene / VideoScene / LayerScene
  └── Actor (Widget with behavior)
        └── ScenarioController
              ├── Detector (Input source)
              │     └── Action → Behavior → Translator
              ├── Role (Output behavior)
              └── Combine (Composition)
```

### Scene Types

Graphy provides three types of scene containers:

| Scene Type | Description |
|------------|-------------|
| `Scene` | Basic scene for simple actor arrangements |
| `VideoScene` | Scene with video background, actors sync with video playback |
| `LayerScene` | Advanced scene with multiple video layers (including transparent videos) |

```dart
// Basic Scene
Scene(
  actors: [...],
  background: BackgroundWidget(),
  onDoneScenario: () => print('All scenarios completed'),
)

// Video Scene with asset
VideoScene.asset(
  actors: [...],
  playAssets: ['assets/video.mp4'],
  isSequencedScene: true,
  combiner: Combine.next,
)

// Layer Scene with multiple video layers
LayerScene(
  resolution: Size(784, 1168),
  layers: [
    LayerWidget(
      asset: 'assets/background.mp4',
      actors: [Actor.videoContol(...)],
    ),
    LayerWidget.transparent(
      asset: 'assets/character.mp4',
      actors: [Actor.layerControl(...)],
    ),
  ],
  actors: [...],
)
```

### Actor

An `Actor` is an interactive element within a scene. Graphy provides various factory constructors for different media types:

```dart
// Basic actor with custom child
Actor(
  scenario: myScenario,
  initialPosition: Offset(100, 100),
  child: MyWidget(),
)

// Image actor
Actor.image(
  scenario: imageScenario,
  asset: 'assets/image.png',
)

// Lottie animation actor
Actor.lottie(
  scenario: lottieScenario,
  asset: 'assets/animation.json',
  height: 200,
)

// GIF actor
Actor.gif(
  scenario: gifScenario,
  asset: 'assets/animation.gif',
  width: 300,
)

// WebP animation actor
Actor.webP(
  scenario: webpScenario,
  asset: 'assets/animation.webp',
  width: 300,
)

// Video actor
Actor.video(
  name: 'myVideo',
  scenario: videoScenario,
  playAssets: ['assets/video.mp4'],
  width: 400,
  height: 300,
)

// Transparent video layer actor
Actor.layer(
  scenario: transparentScenario,
  asset: 'assets/transparent.mp4',
  width: 300,
  height: 400,
)

// Video control actor (for VideoScene)
Actor.videoContol(
  scenario: videoCtrlScenario,
  initialPosition: Offset.zero,
  isExpand: true,
)

// Layer control actor (for LayerScene with transparent video)
Actor.layerControl(
  scenario: layerCtrlScenario,
  initialPosition: Offset(200, 300),
  width: 500,
  height: 700,
)
```

### MultiActor

Group multiple actors that should complete together:

```dart
MultiActor(
  actors: [
    Actor.videoContol(
      name: 'First',
      scenario: firstScenario,
      isInMultiActor: true,
    ),
    Actor.videoContol(
      name: 'Second', 
      scenario: secondScenario,
      isInMultiActor: true,
    ),
  ],
  doneOption: And.ALL_DONE, // or And.ONE_DONE
  allowContinueActing: false,
  allowContinueVisibility: false,
)
```

### ScenarioController

A `ScenarioController` defines how an actor responds to inputs. Extend the appropriate controller based on your media type:

| Controller | Use Case |
|------------|----------|
| `ScenarioController` | Basic widgets |
| `LottieScenarioController` | Lottie animations (provides `lottieController`) |
| `GifScenarioController` | GIF animations (provides `gifController`) |
| `WebPScenarioController` | WebP animations (provides `webPController`) |
| `VideoScenarioController` | Video playback (provides `videoController`) |
| `TransparentVideoScenarioController` | Transparent video (provides `controller`) |

### Detectors (Input Sources)

Graphy provides various detectors to capture user input and events:

```dart
// === Gesture Detectors ===

// Drag gestures
dragGestureDetector.move.delta().toDouble.getX      // Horizontal drag delta
dragGestureDetector.move.delta().toDouble.getY      // Vertical drag delta
dragGestureDetector.move.rub().value                // Rubbing gesture
dragGestureDetector.end.event()                     // Drag end event

// Tap gestures
tapGestureDetector.tap
tapGestureDetector.tapUp.event()

// Long press
longPressGestureDetector.press


// === Sensor Detectors ===

// Accelerometer (device motion)
accelerometerDetector.motion.delta().toDouble.getX

// Sound detection
soundDetector.listen.interpolate(
  accumulate: true,
  duration: Duration(seconds: 2),
).toDouble.value

// Pose detection (body tracking)
poseDetector.pose.move()

// Light sensor
lightDetector.watch


// === Event Detectors ===

// Collision detection
collisionDetector.enter(opponents: ['OtherActorName'])
collisionDetector.exit(opponents: ['OtherActorName'])

// Actor build event (fires when actor is built)
actorBuildDetector.event()
actorBuildDetector.event(id: 'customId')

// Video timing (fires at specific timestamp)
videoPlayerDetector.timing(timing: 3000)            // At 3 seconds
videoPlayerDetector.timing(id: 'myId', timing: 5000)

// Scenario done event
scenarioDoneDetector
```

### Roles (Output Behaviors)

Roles define how actors respond to input values:

```dart
// === Movement ===
Roles<double>().moveHorizontal()
Roles<double>().moveVertical()


// === Rotation ===
Roles<double>().rotateHorizontal(maxDegree: 180)
Roles<EventStateInfo>().rotateHorizontal(
  start: 0,
  end: 180,
  state: EventState.start,
)


// === Lottie Playback ===
Roles<double>().playLottie(lottieController, loopSize: 200)


// === GIF Playback ===
Roles<double>().playGif(gifController, start: 0, end: 1)
Roles<double>().playGif(gifController, start: 0.6, end: 1)


// === WebP Playback ===
Roles<double>().playWebP(webPController, start: 0, end: 1)


// === Video Playback ===
Roles<double>().playVideo(videoController, to: 3000)
Roles<EventStateInfo>().playVideo(
  videoController,
  state: EventState.start,
  loop: true,
)
Roles<EventStateInfo>().playVideo(
  videoController,
  state: EventState.end,
  from: 40000,
  to: 45000,
)
Roles<EventStateInfo>().stopVideo(videoController, state: EventState.end)


// === Transparent Video Playback ===
Roles<EventStateInfo>().playTransparentVideo(
  controller,
  state: EventState.start,
  loop: true,
)
Roles<EventStateInfo>().stopTransparentVideo(controller, state: EventState.end)


// === Sound Playback ===
Roles<EventStateInfo>().playSound(
  asset: 'assets/sound.mp3',
  state: EventState.end,
  id: 'soundId',
)
Roles<EventStateInfo>().stopSound(id: 'soundId', state: EventState.start)


// === Visibility ===
Roles<EventStateInfo>().show(state: EventState.start)
Roles<EventStateInfo>().showChild(state: EventState.start)


// === Animation Effects ===
Roles<double>().growAndShrink()
Roles<double>().waddle()
```

### Combining Scenarios

Use `Combine` to compose multiple scenarios:

```dart
// All scenarios run simultaneously
Combine.and([scenario1, scenario2, scenario3])

// First successful scenario wins
Combine.or([scenario1, scenario2])

// Scenarios run in sequence
Combine.next([scenario1, scenario2, scenario3])

// With priority options
Combine.and(
  [scenario1, scenario2],
  priorityOption: Combine.priorityBest,
  doneOption: And.ALL_DONE,
)
```

## Examples

### Drag to Move and Rotate

```dart
class DragMoveRotateScenario extends ScenarioController {
  @override
  Scenario create() {
    // Horizontal movement
    final signX = dragGestureDetector.move.delta().toDouble.getX;
    final moveX = Roles<double>().moveHorizontal().toList();
    final horizontal = custom<double>([signX], moveX, min: -200, max: 300);

    // Vertical movement
    final signY = dragGestureDetector.move.delta().toDouble.getY;
    final moveY = Roles<double>().moveVertical().toList();
    final vertical = custom<double>([signY], moveY, min: 0, max: 500);

    // Rotation
    final rotateSign = dragGestureDetector.move.delta().toDouble.getX;
    final rotate = Roles<double>().rotateHorizontal(maxDegree: 180).toList();
    final rotation = custom<double>([rotateSign], rotate, min: 0, max: 360);

    return Combine.and([horizontal, vertical, rotation]);
  }
}
```

### Interactive Lottie Animation

```dart
class WalkingRobotScenario extends LottieScenarioController {
  @override
  Scenario create() {
    // Move horizontally with drag
    final dragSign = dragGestureDetector.move.delta().toDouble.getX;
    final moveRole = Roles<double>().moveHorizontal().toList();
    final move = custom<double>([dragSign], moveRole, min: 0, max: 400);

    // Play Lottie animation based on drag distance
    final left = dragGestureDetector.move.delta(id: 'left').toDouble.left;
    final lottieRole = Roles<double>()
        .playLottie(lottieController, loopSize: 200)
        .toList();
    final animate = custom<double>([left], lottieRole, min: 0, max: 400);

    return Combine.and([move, animate]);
  }
}
```

### Transparent Video with Auto-play

```dart
class CharacterScenario extends TransparentVideoScenarioController {
  @override
  Scenario create() {
    // Auto-play when actor is built
    final actor = actorBuildDetector.event();
    final play = Roles<EventStateInfo>().playTransparentVideo(
      controller,
      state: EventState.start,
      loop: true,
    );

    return custom<EventStateInfo>(
      [actor],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );
  }
}
```

### Draggable Transparent Video

```dart
class DraggableLayerScenario extends TransparentVideoScenarioController {
  @override
  Scenario create() {
    // Auto-play
    final actor = actorBuildDetector.event();
    final play = Roles<EventStateInfo>().playTransparentVideo(
      controller,
      state: EventState.start,
      loop: true,
    );
    final autoPlay = custom<EventStateInfo>(
      [actor],
      play.toList(),
      max: EventStateInfo(state: EventState.end),
    );

    // Drag to move
    final dragX = dragGestureDetector.move.delta().toDouble.getX;
    final dragY = dragGestureDetector.move.delta().toDouble.getY;
    final moveX = custom<double>(
      [dragX],
      Roles<double>().moveHorizontal().toList(),
      min: -200,
      max: 300,
    );
    final moveY = custom<double>(
      [dragY],
      Roles<double>().moveVertical().toList(),
      min: 0,
      max: 100,
    );

    return Combine.and([autoPlay, moveX, moveY]);
  }
}
```

### Video with Timing Events

```dart
class VideoTimingScenario extends VideoScenarioController {
  @override
  Scenario create() {
    // Start playing on build
    final build = actorBuildDetector.event();
    final startPlay = Roles<EventStateInfo>()
        .playVideo(videoController, state: EventState.start, to: 3000)
        .toList();
    final start = custom<EventStateInfo>(
      [build],
      startPlay,
      max: EventStateInfo(state: EventState.start),
    );

    // At 3 seconds, play sound
    final timing = videoPlayerDetector.timing(timing: 3000);
    final playSound = Roles<EventStateInfo>()
        .playSound(
          asset: 'assets/sound/effect.mp3',
          state: EventState.end,
          id: 'effect',
        )
        .toList();
    final sound = custom<EventStateInfo>(
      [timing],
      playSound,
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.next([start, sound]);
  }
}
```

### Pose Detection

```dart
class PoseScenario extends VideoScenarioController {
  @override
  Scenario create() {
    // Control video with body pose
    final pose = poseDetector.pose.move();
    final play = Roles<double>().playVideo(videoController, to: 3000).toList();
    
    return custom<double>([pose], play, min: 0, max: 10);
  }
}
```

### Sound-Reactive Animation

```dart
class SoundReactiveScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = soundDetector.listen
        .interpolate(accumulate: true, duration: Duration(seconds: 2))
        .toDouble
        .value;
    
    final role = Roles<double>().rotateHorizontal().toList();

    return custom<double>([sign], role, min: 0, max: 40000000000000);
  }
}
```

### Collision Detection

```dart
class CollisionScenario extends VideoScenarioController {
  @override
  Scenario create() {
    // Play video when entering collision
    final enterCollision = collisionDetector.enter(opponents: ['Wall']);
    final playRole = Roles<EventStateInfo>()
        .playVideo(videoController, state: EventState.start)
        .toList();
    final onEnter = custom<EventStateInfo>(
      [enterCollision],
      playRole,
      max: EventStateInfo(state: EventState.end),
    );

    // Stop video when exiting collision
    final exitCollision = collisionDetector.exit(opponents: ['Wall']);
    final stopRole = Roles<EventStateInfo>()
        .stopVideo(videoController, state: EventState.end)
        .toList();
    final onExit = custom<EventStateInfo>(
      [exitCollision],
      stopRole,
      max: EventStateInfo(state: EventState.start),
    );

    return Combine.and([onEnter, onExit]);
  }
}
```

### Actor with Collider

```dart
// Circle collider
Actor.video(
  name: 'Player',
  scenario: playerScenario,
  width: 200,
  height: 300,
  playAssets: ['assets/player.mp4'],
  collider: CircleCollider(
    shape: CircleColliderShape(
      localPosition: Offset(100, 150),
      radius: 100,
    ),
    color: Colors.blue,
  ),
)

// Rectangle collider
Actor(
  name: 'Wall',
  scenario: wallScenario,
  initialPosition: Offset(0, 400),
  width: 500,
  height: 168,
  collider: RectangleCollider(
    shape: RectangleColliderShape(
      localPosition: Offset(0, 0),
      size: Size(500, 168),
    ),
    color: Colors.amber,
  ),
  child: Image.asset('assets/wall.png'),
)
```

### Sequential GIF Animation

```dart
class SequentialGifScenario extends GifScenarioController {
  @override
  Scenario create() {
    // Phase 1: drag down to progress 0-60%
    final dragDown = dragGestureDetector.move.delta().toDouble.getY;
    final phase1 = Roles<double>()
        .playGif(gifController, start: 0, end: 0.6)
        .toList();
    final gif1 = custom<double>([dragDown], phase1, min: 0, max: 200);

    // Phase 2: rub gesture to complete 60-100%
    final rub = dragGestureDetector.move.rub().value;
    final phase2 = Roles<double>()
        .playGif(gifController, start: 0.6, end: 1)
        .toList();
    final gif2 = custom<double>([rub], phase2, min: 0, max: 1500);

    // Run phases in sequence
    return Combine.next([gif1, gif2]);
  }
}
```

### LayerScene with Multiple Video Layers

```dart
class LayerSceneExample extends StatelessWidget {
  final background = BackgroundScenario();
  final character = CharacterScenario();
  final item = ItemScenario();

  @override
  Widget build(BuildContext context) {
    return LayerScene(
      resolution: Size(784, 1168),
      layers: [
        // Background video layer
        LayerWidget(
          asset: 'assets/videos/background.mp4',
          actors: [
            Actor.videoContol(
              scenario: background,
              initialPosition: Offset.zero,
              isExpand: true,
            ),
          ],
        ),
        // Transparent character layer
        LayerWidget.transparent(
          asset: 'assets/videos/character.mp4',
          actors: [
            Actor.layerControl(
              scenario: character,
              initialPosition: Offset(200, 300),
              width: 500,
              height: 700,
            ),
          ],
        ),
      ],
      // Additional actors on top
      actors: [
        Actor.layer(
          scenario: item,
          asset: 'assets/videos/item.mp4',
          initialPosition: Offset(100, 800),
          width: 200,
          height: 200,
        ),
      ],
    );
  }
}
```

## Project Structure

```
lib/
├── graphy.dart              # Main export file
└── src/
    ├── actor/               # Actor widgets and types
    │   ├── actor.dart       # Actor widget with factory constructors
    │   └── multi.actor.dart # MultiActor for grouping
    ├── scene/               # Scene containers
    │   ├── scene.dart       # Basic Scene
    │   ├── video.scene.dart # VideoScene
    │   └── layer.scene.dart # LayerScene with LayerWidget
    ├── scenario/            # Scenario controllers
    │   ├── scenario_controller.dart
    │   ├── lottie.scenario_controller.dart
    │   ├── gif.scenario_controller.dart
    │   ├── webp.scenario_controller.dart
    │   ├── video.scenario_controller.dart
    │   └── transparent_video.scenario_controller.dart
    ├── detector/            # Input detectors
    │   ├── gesture/         # Touch, drag, tap, long press
    │   ├── event/           # Accelerometer, sound, pose, light
    │   └── common/          # Collision, video timing, actor build
    ├── role/                # Output behaviors
    │   ├── animation/       # Animation effects
    │   ├── audio/           # Audio player
    │   └── video/           # Video player
    ├── sign/                # Input signal types
    ├── quark/               # Core reactive system
    ├── collision/           # Collision detection system
    └── utils/               # Utilities
```

## Requirements

- Flutter SDK >= 1.17.0
- Dart SDK >= 3.3.0

## Platform Support

| Platform | Support |
|----------|---------|
| iOS | ✅ |
| Android | ✅ |
| Web | ✅ |
| macOS | ✅ |
| Windows | ✅ |
| Linux | ✅ |

## Dependencies

- `lottie` - Lottie animation support
- `gif` - GIF animation support
- `video_player` - Video playback
- `media_kit` - Advanced media playback
- `sensors_plus` - Device sensor access
- `just_audio` - Audio playback
- `graphy_transparent_video` - Transparent video support
- `graphy_pose_detector` - Pose detection support

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Contact

For questions, bug reports, technical support, or partnership inquiries, please contact us at:

📧 **Email**: [muabe.inc@gmail.com](mailto:muabe.inc@gmail.com)

We welcome:
- Bug reports and feature requests
- Technical support inquiries
- Partnership and collaboration proposals
- General questions about the framework
