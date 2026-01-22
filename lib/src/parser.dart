// ignore_for_file: avoid_dynamic_calls

import 'package:flutter/material.dart';
import 'package:graphy/graphy.dart';

typedef Generator = _WebPScenarioController Function();

class Parser {
  final map = {
    "webP": () => _WebPScenarioController(),
    "tapGestureDetector": (ScenarioController controller) =>
        controller.tapGestureDetector,
    "webPController": (WebPScenarioController controller) =>
        controller.webPController,
    "EventStateInfo": () => Roles<EventStateInfo>(),
    "changeWebPAsset": (
      Roles<EventStateInfo> roles,
      WebPController controller,
      Autostart autoStart,
      String asset,
      Duration duration,
    ) =>
        roles.changeWebPAsset(
          controller,
          autoStart: autoStart,
          asset: asset,
          duration: duration,
        )
  };

  Actor test() {
    final interaction = json['interactions']![0];

    final controller = (map[interaction['controllerType']! as String]!)();

    (controller as _WebPScenarioController).settter(() {
      final tapIn = controller.tapGestureDetector.tapUp.event();

      final roles =
          map[(interaction['scenarios']! as List)[0]['scenarios'][0]['type']];

      final replaceOut = (map[(interaction['scenarios']! as List)[0] // tap 시나리오
          ['scenarios'][0]['roles'][0]['name']]! as Function(
        Roles<EventStateInfo> roles,
        WebPController controller,
        Autostart autoStart,
        String asset,
        Duration duration,
      ))(
        roles!() as Roles<EventStateInfo>,
        controller.webPController,
        Autostart.once,
        'assets/sun_wind/whole/windAndSun_S1_M17_i_man_v1.zip',
        const Duration(milliseconds: 1633),
      );

      // final methodName = map[(interaction['scenarios']! as List)[0] // tap 시나리오
      //     ['scenarios'][0]['roles'][0]['name']]!;

      final tapReplaceAsset = controller.custom<EventStateInfo>(
          [tapIn], (replaceOut as Roles<EventStateInfo>).toList(),
          max: EventStateInfo(state: EventState.end));

      final scenario = Combine.and([tapReplaceAsset]);
      return scenario;
    });

    final actor = Actor.layer(
      name: interaction['id']! as String,
      scenario: controller,
      asset: 'assets/sun_wind/whole/windAndSun_S1_b_man_v1.zip',
      width: 297,
      height: 460,
      initialPosition: const Offset(1180, 373),
    );

    return actor;
  }
}

/// reflactable을 이용한다면??
// {
//   "controllerType" : "webP",
//   "scenarios": [
//     {
//       "detector" : "tapGestureDetector",
//       "detectType" : "tapUp",
//       "method": "event",
//       "scenarioType":"EventStateInfo"
//       "roles":[
//         {
//           "name" : "changeWebPAsset",
//           "params" : {
//             "assets" :"../"
//             "autoStart" :"once",
//             "duration" : 1633,
//           }
//         }
//       ]
//     }
//   ]
// }
class _WebPScenarioController extends WebPScenarioController {
  late Scenario Function() gen;

  void settter(Scenario Function() scenarioGen) {
    gen = scenarioGen;
  }

  @override
  Scenario create() {
    gen();
    return gen();
  }
}

////
//////
///
///
final json = {
  "interactions": [
    /// Man 시나리오 내용
    {
      "id": "MAN",
      "controllerType": "webP",
      "combineType": "and",
      "scenarios": [
        {
          "combineType": "and",
          "scenarios": [
            {
              "detector": "tapGestureDetector",
              "action": "tapUp",
              "method": {"name": "event", "params": null},
              "type": "EventStateInfo",
              "min": null,
              "max": {"type": "EventStateInfo", "state": "EventState.start"},
              "roles": [
                {
                  "name": "changeWebPAsset",
                  "params": {
                    "webPController": "webPController",
                    "asset":
                        'assets/sun_wind/whole/windAndSun_S1_M17_i_man_v1.zip',
                    "autoStart": Autostart.once,
                    "duration": const Duration(milliseconds: 1633),
                  },
                }
              ],
            }
          ],
        }
      ],
    },

    /// Wind 시나리오 내용
    {
      "id": "actor의 Id",
      "controllerType": "webP",
      "combineType": "and",
      "scenarios": [
        {
          "combineType": "next",
          "scenarios": [
            {
              "detector": "dragGestureDetector",
              "action": "start",
              "method": {"name": "event", "params": null},
              "type": "EventStateInfo",
              "min": null,
              "max": {"type": "EventStateInfo", "state": "EventState.start"},
              "roles": [
                {
                  "name": "changeWebPAsset",
                  "params": {
                    "webPController": "webPController",
                    "asset": "assets/sun_wind/frames_wind.zip"
                  }
                }
              ]
            },
            {
              "detector": "dragGestureDetector",
              "action": "move",
              "method": {"name": "delta", "params": null},
              "type": "double",
              "translator": "getX",
              "min": 0,
              "max": -400,
              "roles": [
                {
                  "name": "playWebP",
                  "params": {
                    "webPController": "webPController",
                    "start": 1,
                    "end": 0
                  }
                }
              ]
            }
          ]
        },
        {
          "combineType": "next",
          "scenarios": [
            {
              "detector": "dragGestureDetector",
              "action": "end",
              "method": {"name": "event", "params": null},
              "type": "EventStateInfo",
              "min": null,
              "max": {"type": "EventStateInfo", "state": "EventState.end"},
              "roles": [
                {
                  "name": "playWebP",
                  "params": {"webPController": "webPController"}
                }
              ]
            },
            {
              "detector": "animationControllerDetector",
              "method": {
                "name": "end",
                "params": {"id": "windDragEnd"}
              },
              "type": "EventStateInfo",
              "min": null,
              "max": {"type": "EventStateInfo", "state": "EventState.end"},
              "roles": [
                {
                  "name": "changeWebPAsset",
                  "params": {
                    "webPController": "webPController",
                    "autoStart": "Autostart.once",
                    "state": {
                      "type": "EventStateInfo",
                      "state": "EventState.end"
                    },
                    "assetSelector":
                        "(priority) {return priority < 0.7? 'assets/sun_wind/windAndSun_S1_M2_i_wind_S_v2.zip': priority >= 0.7 && priority < 0.95? 'assets/sun_wind/windAndSun_S1_M3_i_wind_M_v2.zip': 'assets/sun_wind/windAndSun_S1_M4_i_wind_L_v2.zip';}"
                  }
                }
              ]
            }
          ]
        }
      ]
    }
  ]
};
