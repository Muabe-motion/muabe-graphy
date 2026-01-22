import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

class Renewal extends StatefulWidget {
  const Renewal({super.key});

  @override
  State<Renewal> createState() => _RenewalState();
}

class _RenewalState extends State<Renewal> {
  var windScenario = WindScenario();
  var sunScenario = SunScenario();
  var pigScenario = PigScenario();
  var manScenario = ManScenario();
  var empty = EmptyScenario();
  var key = UniqueKey();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Scene(
        key: key,
        background: const [
          Background(asset: 'assets/sun_wind/windAndSun_S1_b_BG_v1.jpg'),
        ],
        actors: [
          /// 나그네
          Actor.layer(
            name: 'MAN',
            scenario: manScenario,
            asset: 'assets/sun_wind/whole/windAndSun_S1_b_man_v1.zip',
            width: 297,
            height: 460,
            initialPosition: const Offset(1180, 373),
            // asset: 'assets/sun_wind/part/windAndSun_S1_b_man_x961y0_v3.zip',
            // layerInfo: LayerInfo(
            //   width: 700,
            //   height: 1206,
            //   initialPosition: const Offset(961, 0),
            // ),
            autoStart: Autostart.once,
          ),

          /// 풀 + 돼지
          Actor.layer(
            name: 'PIG',
            scenario: pigScenario,
            asset: 'assets/sun_wind/whole/windAndSun_S1_b_pig_v1.zip',
            // asset: 'assets/sun_wind/part/windAndSun_S1_b_pig_x0y0_v3.zip',
            // layerInfo: LayerInfo(
            //   width: 1844,
            //   height: 628,
            //   initialPosition: const Offset(0, 0),
            // ),
            autoStart: Autostart.once,
            sectionColor: Colors.red,
          ),

          // /// 바람
          Actor.layer(
            name: 'WIND',
            scenario: windScenario,
            asset: 'assets/sun_wind/whole/windAndSun_S1_b_wind_v1.zip',
            width: 676,
            height: 1047,
            initialPosition: const Offset(1946, 87),
            // asset: 'assets/sun_wind/part/windAndSun_S1_b_wind_x1904y0_v3.zip',
            // initialPosition: const Offset(1904, 0),
            // layerInfo: LayerInfo(
            //   width: 718,
            //   height: 1206,
            //   initialPosition: const Offset(1904, 0),
            // ),
          ),

          // /// 태양 - 불줄기
          Actor.layer(
            scenario: empty,
            asset: 'assets/sun_wind/whole/windAndSun_S1_b_sun_fire_v1.zip',
            // asset: 'assets/sun_wind/part/windAndSun_S1_b_sun_fire_x0y0_v3.zip',
            // layerInfo: LayerInfo(
            //   width: 780,
            //   height: 1206,
            //   initialPosition: const Offset(0, 0),
            // ),
            width: MediaQuery.of(context).size.width,
          ),

          // /// 태양 - 얼굴
          Actor.layer(
            name: 'SUN',
            scenario: sunScenario,
            asset: 'assets/sun_wind/whole/windAndSun_S1_b_sun_face_v1.zip',
            width: 676,
            height: 1200,
            initialPosition: const Offset(0, 0),
            // asset: 'assets/sun_wind/part/windAndSun_S1_b_sun_face_x0y0_v3.zip',
            // layerInfo: LayerInfo(
            //   width: 780,
            //   height: 1206,
            //   initialPosition: const Offset(0, 0),
            // ),
            autoStart: Autostart.no,
          ),
        ],
      ),
      floatingActionButton: SizedBox(
        height: 70,
        width: 70,
        child: FloatingActionButton(
          onPressed: () {
            windScenario = WindScenario();
            sunScenario = SunScenario();
            pigScenario = PigScenario();
            manScenario = ManScenario();
            empty = EmptyScenario();
            key = UniqueKey();
            setState(() {});
          },
          child: const Icon(
            Icons.arrow_forward_ios_rounded,
            size: 30,
          ),
        ),
      ),
    );
  }
}

class WindScenario extends WebPScenarioController {
  @override
  Scenario create() {
    /// ======= 바람 강중약 시나리오 시작 =======
    final s1m1InStart = dragGestureDetector.start.event();
    final s1m1OutStart = Roles<EventStateInfo>()
        .changeWebPAsset(
          webPController,
          asset: 'assets/sun_wind/whole/windAndSun_S1_M1_i_wind_v1.zip',
        )
        .toList();

    final s1m1Start = custom<EventStateInfo>(
      [s1m1InStart],
      s1m1OutStart,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );

    final s1m1InDrag = dragGestureDetector.move.delta().toDouble.getX;
    final s1m1OutDrag = Roles<double>()
        .playWebP(
          webPController,
          start: 0,
          end: 1,
        )
        .toList();

    final s1m1Drag = custom<double>(
      [s1m1InDrag],
      s1m1OutDrag,
      min: 0,
      max: -400,
    );

    final dragEndIn = dragGestureDetector.end.event();
    final playRest = Roles<EventStateInfo>().playWebP(webPController).toList();
    final dragEnd = custom<EventStateInfo>(
      [dragEndIn],
      playRest,
      max: EventStateInfo(state: EventState.end),
    );

    final dragOut = animationControllerDetector.end(id: 'windDragEnd');
    final replace2 = Roles<EventStateInfo>().changeWebPAsset(
      webPController,
      autoStart: Autostart.once,
      state: EventStateInfo(state: EventState.end),
      assetSelector: (priority) {
        return priority < 0.7
            ? 'assets/sun_wind/whole/windAndSun_S1_M2_i_wind_S_v2.zip'
            : priority >= 0.7 && priority < 0.95
                ? 'assets/sun_wind/whole/windAndSun_S1_M3_i_wind_M_v2.zip'
                : 'assets/sun_wind/whole/windAndSun_S1_M4_i_wind_L_v2.zip';
      },
    ).toList();
    final blow = custom<EventStateInfo>(
      [
        dragOut,
      ],
      replace2,
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    /// ======= 바람 강중약 시나리오 끝 =======

    return Combine.and(
      [
        Combine.next([
          s1m1Start,
          s1m1Drag,
        ]),
        Combine.next([
          dragEnd,
          blow,
        ]),
      ],
      priorityOption: Combine.priorityWorst,
    );
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'SUN',
      actionID: 'sunLongPress',
      roles: Roles<EventStateInfo>()
          .changeWebPAsset(
            webPController,
            asset: 'assets/sun_wind/whole/windAndSun_S1_M16_i_wind_v1.zip',
            autoStart: Autostart.once,
            duration: const Duration(
              milliseconds: 1000,
            ),
          )
          .toList(),
      self: this,
    );

    super.connect(connectionBuilder);
  }
}

class ManScenario extends WebPScenarioController {
  @override
  Scenario create() {
    final tapIn = tapGestureDetector.tapUp.event();
    final replaceOut = Roles<EventStateInfo>()
        .changeWebPAsset(
          webPController,
          asset: 'assets/sun_wind/whole/windAndSun_S1_M17_i_man_v1.zip',
          autoStart: Autostart.once,
          duration: const Duration(milliseconds: 1633),
        )
        .toList();
    final tapReplaceAsset = custom<EventStateInfo>([tapIn], replaceOut,
        max: EventStateInfo(state: EventState.end));

    return Combine.and([tapReplaceAsset]);
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'WIND',
      actionID: 'windDragEnd',
      roles: Roles<EventStateInfo>().changeWebPAsset(
        webPController,
        autoStart: Autostart.once,
        duration: const Duration(milliseconds: 3069),
        state: EventStateInfo(state: EventState.end),
        assetSelector: (priority) {
          return priority < 0.7
              ? 'assets/sun_wind/whole/windAndSun_S1_M5_i_man_S_v1.zip'
              : priority >= 0.7 && priority < 0.95
                  ? 'assets/sun_wind/whole/windAndSun_S1_M6_i_man_M_v1.zip'
                  : 'assets/sun_wind/whole/windAndSun_S1_M7_i_man_L_v1.zip';
        },
      ).toList(),
      self: this,
    );
    connectionBuilder(
      targetName: 'SUN',
      actionID: 'sunLongPress',
      roles: Roles<EventStateInfo>()
          .changeWebPAsset(
            webPController,
            asset: 'assets/sun_wind/whole/windAndSun_S1_M14_i_man_v1.zip',
            autoStart: Autostart.once,
            duration: const Duration(milliseconds: 1799),
          )
          .toList(),
      self: this,
    );

    super.connect(connectionBuilder);
  }
}

class SunScenario extends WebPScenarioController {
  @override
  Scenario create() {
    final longpressStart =
        longPressGestureDetector.longPress.event(id: 'sunLongPress');
    final replace = Roles<EventStateInfo>()
        .changeWebPAsset(
          webPController,
          asset: 'assets/sun_wind/whole/windAndSun_S1_M11_i_sun_face_v1.zip',
          autoStart: Autostart.no,
        )
        .toList();
    final replaceAsset = custom<EventStateInfo>(
      [longpressStart],
      replace,
      max: EventStateInfo(
        state: EventState.start,
      ),
    );

    final longpress = longPressGestureDetector.longPress.hold().value;
    final play =
        Roles<double>().playWebP(webPController, start: 0, end: 1).toList();
    final longPlay = custom<double>(
      [longpress],
      play,
      min: 0,
      max: 4000,
    );

    final longPressEnd = longPressGestureDetector.end.event();
    final playRest = Roles<EventStateInfo>().playWebP(webPController).toList();
    final longPlayRest = custom<EventStateInfo>(
      [longPressEnd],
      playRest,
      max: EventStateInfo(state: EventState.end),
    );

    return Combine.next([
      replaceAsset,
      Combine.and([longPlay, longPlayRest])
    ]);
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'WIND',
      actionID: 'windDragEnd',
      roles: Roles<EventStateInfo>().changeWebPAsset(
        webPController,
        autoStart: Autostart.once,
        state: EventStateInfo(state: EventState.end),
        assetSelector: (priority) {
          return priority < 0.7
              ? 'assets/sun_wind/whole/windAndSun_S1_M8_i_sun_face_v1.zip'
              : priority >= 0.7 && priority < 0.95
                  ? 'assets/sun_wind/whole/windAndSun_S1_M9_i_sun_face_v1.zip'
                  : 'assets/sun_wind/whole/windAndSun_S1_M10_i_sun_face_v1.zip';
        },
      ).toList(),
      self: this,
    );
    super.connect(connectionBuilder);
  }
}

class PigScenario extends WebPScenarioController {
  @override
  Scenario create() {
    return Combine.and([]);
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'WIND',
      actionID: 'windDragEnd',
      roles: Roles<EventStateInfo>().changeWebPAsset(
        webPController,
        autoStart: Autostart.once,
        state: EventStateInfo(state: EventState.end),
        assetSelector: (priority) {
          return priority < 0.7
              ? 'assets/sun_wind/whole/windAndSun_S1_M2_i_grass_S_v1.zip'
              : priority >= 0.7 && priority < 0.95
                  ? 'assets/sun_wind/whole/windAndSun_S1_M3_i_grass_M_v1.zip'
                  : 'assets/sun_wind/whole/windAndSun_S1_M4_i_grass_L_v1.zip';
        },
      ).toList(),
      self: this,
    );

    super.connect(connectionBuilder);
  }
}

class EmptyScenario extends WebPScenarioController {
  @override
  Scenario create() {
    return Combine.next([]);
  }
}
