import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:graphy/graphy.dart';

/// 25.01.10
/// 비율의 비밀을 밝힘
///
/// 두 화면에 올릴 요소에 지정한 논리적 픽셀 * ratio가 화면에서 동일한 크기, 위치로 나타난다?
/// 이때 ratio는 두 화면 사이의 비율이라는 의미
///
/// 예를들어, 패드의 가로, 세로를 각각 1이라고 두고
/// 아이폰의 가로, 세로를 비율로 계산하면 (이때 크기는 실제 Stack 영역의 가로 세로 크기)
///
/// 가로 = 1 : 832/1376
/// 세로 = 1 : 426.6/705.6
///
/// 이것이 이미지의 축소율이랑 일치!
///
/// 이전에 계산했던
/// 가로 : 705.6 / 1202 : 426 / 1202
/// 세로 : 344/586 : 208/586
///
/// 1 : 832/736 = 344/586 : 208/586 -> 계산해보면 성립하는 식임
/// 즉, 이미지의 축소율 => 각 화면끼리의 상대적 축소율이라고 할 수 있음
///
/// 특정 화면을 기준(1)으로 삼고 개발할 순 없기 때문에,
/// 동일한 규칙으로 비율을 만들어 내야함
///
/// => 배경의 축소율 = Scene의 Stack 이 실제 화면 크기 내에서 축소된 비율
/// 이므로, Stack의 크기와 화면의 크기로 비율을 만들어 내면 됨
///
/// ========================================================================================
///
/// 25.01.09
/// 배경의 비율에 맞춘다.
/// 부모의 constraint나 fit 등에 걸리지 않으면 이미지는 그냥 자기 자신의
/// 크기대로 그려질 것.
///
/// 배경 위에 특정 위치에 액터를 올리는 거라면.
/// 배경이 축소 되는 비율에 따라 위에 올라가는
/// 모든 위젯의 크기, 위치를 조정해야하는 것이 맞음
///
/// Origin size, position을
/// 배경에 대한 상대적 위치, 배경에 대한 상대적 크기로 변환해 주는거지
/// 이 과정을 거치면 기기에 따라 다르게 보여지는 현상이 없어질 것.
///
/// ========================================================================================
///
/// 25.01.08
/// 자, Actor의 위치는 배경에서 어디에 위치할 것인가? 를 정하는거지??
/// 그럼 Actor의 위치가 배경에서 상대적으로 얼만큼 움직일건지,
/// 배경에서 상대적으로 어떤 크기 만큼 커질건지를 보정해줘야 하잖아
/// 그리고 그게 바로 Scale 값이고
///
/// 즉, 그러니까 Scale 은 배경 이미지가 실제 사이즈 대비
/// 얼만큼 변화 됐는가를 기준으로 계산되고
///
/// 각 Actor는 배경이 보정된 Scale 값 만큼 위치, 크기를 똑같이 보정 받으면 되는거임
///
/// 기기마다 배경이 받은 보정치 = 각 Actor가 받아야할 보정치 니까
/// 기기 신경 안쓰고 그냥 배경 <-> Actor 만 신경쓰면 됨
///
/// 기존에는 보정 신경 안쓰고 그냥 300px이라고 해버리니까
/// 기기 해상도에 따라 절대 값 300px 만큼 크기나 위치가 정해져 버리니까
/// 같은 300px 이라도 패드에선 작고, 모바일에선 크고 그런거지(Dpi 개념)
///
///
/// 그 예로, 지금 배경 Row의 자식을 한개로 줄여봐라
/// 그럼 이미지 보정치, Scale이 달라지겠지??
///
/// 그럼 배우 크기 위치 다 틀어지지?
/// 그럼 Scale 업데이트 해주면 또 원래 위치 찾아감.
///
///
/// 이런식이라면.
/// 왼쪽 이미지의 크기에 의존해서 전체 Actor 위치 크기 설정하는 것.
///
/// 그럼 좌측 이미지와 우측 이미지의 크기가 다르다면??
///
/// => 애초에 지금은 flex로 되어 있어서 양쪽이 다르게가 돼?
/// 양쪽 합쳐진 width가 전체 디바이스 너비에 꽉 차게 위젯 설계가 되나?
/// scaleX = (MediaQuery.of(context).size.width > 1000 ? 344.0 : 208.0) / 586;
/// scaleY =
///     (MediaQuery.of(context).size.width > 1000 ? 705.6 : 426.6) / 1202;

/// scaleX = MediaQuery.of(context).size.width > 1000 ? 1 : 832 / 1376;
/// scaleY = MediaQuery.of(context).size.width > 1000 ? 1 : 426.6 / 705.6;
/// scaleX = MediaQuery.of(context).size.width > 1000 ? 1 : 832 / 956;
/// scaleY = MediaQuery.of(context).size.width > 1000
///     ? 705.6 / 1032
///     : 426.6 / 440.0;
class RaccoonMan1 extends StatefulWidget {
  const RaccoonMan1({super.key});

  @override
  State<RaccoonMan1> createState() => _RaccoonMan1State();
}

class _RaccoonMan1State extends State<RaccoonMan1> {
  @override
  Widget build(BuildContext context) {
    final empty = EmptyScenario();
    final door = DoorScenario();
    final doorLeft = DoorLeftScenario();
    final doorRight = DoorRightScenario();
    final textShow = ShowTextScenario();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: Scene(
          background: const [
            Background(
              asset: 'assets/images/raccoon/#1.png',
              // preLayer: [
              // Layer(
              //   asset: 'assets/images/raccoon/vman.gif',
              //   left: 110,
              //   bottom: 110,
              //   width: 350,
              // ),
              // ],
            ),
            Background(
              asset: 'assets/images/raccoon/#2.png',
            )
          ],
          actors: [
            Actor(
              scenario: empty,
              initialPosition: const Offset(850, 240),
              height: 820,
              width: 400,
              child: Image.asset(
                'assets/images/raccoon/leaves.gif',
                fit: BoxFit.fitHeight,
              ),
            ),
            Actor(
              scenario: empty,
              initialPosition: const Offset(560, 677),
              width: 180,
              child: Image.asset(
                'assets/images/raccoon/너굴맨.png',
              ),
            ),
            Actor(
              scenario: doorLeft,
              name: 'LeftDoor',
              initialPosition: const Offset(564, 642),
              align: Alignment.centerLeft,
              height: 214,
              child: Image.asset(
                'assets/images/raccoon/왼쪽문.png',
              ),
            ),
            Actor(
              scenario: doorRight,
              initialPosition: const Offset(633, 642),
              align: Alignment.centerRight,
              height: 214,
              child: Image.asset(
                'assets/images/raccoon/오른쪽문.png',
              ),
            ),
            Actor(
              align: Alignment.centerRight,
              initialPosition: const Offset(131, 745),
              scenario: door,
              width: 246,
              child: Image.asset(
                'assets/images/raccoon/big_door.png',
              ),
            ),
            Actor(
              scenario: textShow,
              initialPosition: const Offset(1600, 500),
              initialScale: 0,
              name: 'text',
              height: 150,
              child: Image.asset(
                'assets/images/raccoon/text_no_rain.png',
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: SizedBox(
        height: 70,
        width: 70,
        child: FloatingActionButton(
          onPressed: () {
            context.push('/chestnut/2');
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

class EmptyScenario extends ScenarioController {
  @override
  Scenario create() {
    return Combine.or([]);
  }
}

class VideoScenario extends VideoScenarioController {
  @override
  Scenario create() {
    return Combine.or([]);
  }
}

class DoorScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getX;
    final roles = Roles<double>().rotateHorizontal(maxDegree: 180).toList();

    final scenario = custom<double>(
      [sign],
      roles,
      min: 0,
      max: 90,
    );

    return scenario;
  }
}

class DoorLeftScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getX;
    final roles = Roles<double>().rotateHorizontal(maxDegree: 180).toList();

    final scenario = custom<double>(
      [sign],
      roles,
      min: 0,
      max: -90,
    );

    final dragEnd = dragGestureDetector.end.event(id: 'LeftDoor');
    final dragEndScenario = custom<EventStateInfo>(
      [dragEnd],
      [],
      max: EventStateInfo(
        state: EventState.end,
      ),
    );

    return Combine.and([
      scenario,
      dragEndScenario,
    ]);
  }
}

class DoorRightScenario extends ScenarioController {
  @override
  Scenario create() {
    final sign = dragGestureDetector.move.delta().toDouble.getX;
    final roles = Roles<double>().rotateHorizontal(maxDegree: 180).toList();

    final scenario = custom<double>(
      [sign],
      roles,
      min: 0,
      max: 90,
    );

    return scenario;
  }
}

class ShowTextScenario extends ScenarioController {
  @override
  Scenario create() {
    return Combine.and([]);
  }

  @override
  void connect(ConnectionBuilder connectionBuilder) {
    connectionBuilder(
      targetName: 'LeftDoor',
      actionID: 'LeftDoor',
      roles: Roles<EventStateInfo>()
          .show(trigger: EventState.end, curve: Curves.elasticOut)
          .toList(),
      self: this,
    );
    super.connect(connectionBuilder);
  }
}
