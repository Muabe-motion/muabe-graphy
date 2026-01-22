import 'package:flutter/material.dart';

abstract class Stage {
  final String name;
  Stage Function(Stage prev)? next;

  Stage(this.name);
}

class Actor extends Stage {
  Actor(super.name);
}

class Multi extends Stage {
  final String combine;
  final List<Stage> elements;

  Multi.or(super.name, {required this.elements}) : combine = 'or';
  Multi.and(super.name, {required this.elements}) : combine = 'and';
}

void main() {
  runApp(const BranchTestApp());
}

class BranchTestApp extends StatelessWidget {
  const BranchTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: BranchTestScreen(),
    );
  }
}

class BranchTestScreen extends StatefulWidget {
  const BranchTestScreen({super.key});

  @override
  State<BranchTestScreen> createState() => _BranchTestScreenState();
}

// Actor와 부모 Multi를 함께 저장하는 클래스
class ActorWithParent {
  final Actor actor;
  final Multi parent;

  ActorWithParent(this.actor, this.parent);
}

class _BranchTestScreenState extends State<BranchTestScreen> {
  late final Stage startStage;
  List<ActorWithParent> currentActors = []; // 현재 표시할 Actor들과 부모 정보
  Stage? currentSingleStage; // Multi 밖의 단독 Stage (Actor)
  List<String> history = []; // 각 단계별 이름 (Multi.and는 "a/b/c" 형태)
  Multi? currentMulti; // 현재 Multi 컨텍스트 추적
  Map<Multi, List<String>> selectedByParent = {}; // 각 부모 Multi별 선택된 Actor들
  Multi? lockedParent; // Multi.or에서 선택된 부모 (다른 부모는 비활성화)
  Stage? previousStage; // 이전 단계 추적 (next 함수의 prev로 사용)

  @override
  void initState() {
    super.initState();
    startStage = _buildBranchStructure();
    currentSingleStage = startStage;
  }

  Stage _buildBranchStructure() {
    final Actor one = Actor('one');
    final Actor two = Actor('two');
    final Actor three = Actor('three');
    final Actor four = Actor('four');
    final Actor five = Actor('five');
    final Actor six = Actor('six');
    final Actor seven = Actor('seven');
    final Actor eight = Actor('eight');
    final Actor nine = Actor('nine');
    final Actor ten = Actor('ten');
    final Actor eleven = Actor('eleven');
    final Actor twelve = Actor('twelve');
    final Actor thirteen = Actor('thirteen');
    final Actor fourteen = Actor('fourteen');

    /// ===================
    /// ====== case1 ======
    /// ===================
    // Layer1
    // one.next = Multi.or('MOne', elements: [two, three, four]);

    // // Layer2
    // two.next = Multi.or('MTwo', elements: [five, six]);
    // three.next = Multi.or('MThree', elements: [six, seven]);
    // four.next = eight;

    // // Layer3
    // five.next = nine;
    // six.next = ten;
    // seven.next = nine;
    // eight.next = ten;

    // // Layer4
    // nine.next = eleven;
    // ten.next = eleven;

    /// ===================
    /// ====== case2 ======
    /// ===================
    // Layer4
    // nine.next = eleven;
    // ten.next = eleven;

    // // Layer3
    // final Stage m56 = Multi.and('m56', elements: [five, six])..next = nine;
    // final Stage m78 = Multi.and('m78', elements: [seven, eight])..next = ten;
    // final Stage m56m78 = Multi.or('m56m78', elements: [m56, m78]);

    // // Layer2
    // final m234 = Multi.and('m234', elements: [two, three, four])..next = m56m78;

    // // Layer1
    // one.next = m234;

    /// ===================
    /// ====== case3 ======
    /// ===================
    final mTwoThree = Multi.and('mTwoThree', elements: [two, three]);
    final mTwoThreeFour =
        Multi.or('mTwoThreeFour', elements: [mTwoThree, four]);
    final mFiveSixSeven =
        Multi.and('mFiveSixSeven', elements: [five, six, seven]);
    final mEightNine = Multi.and('mEightNine', elements: [eight, nine]);

    // final _eight = Actor('_eight');
    // final _seven = Actor('_seven');
    // final _mEightNine = Multi.and('mEightNine', elements: [_eight, _seven]);

    final mEightNineTen =
        Multi.or('mEightNineTen', elements: [mEightNine, ten]);

    one.next = (_) => mTwoThreeFour;

    mTwoThree.next = (_) => mFiveSixSeven;
    four.next = (_) => seven;

    mFiveSixSeven.next = (_) => mEightNine;
    seven.next = (_) => mEightNineTen;

    mEightNine.next =
        (prev) => prev == mFiveSixSeven ? eleven : twelve; // ===> 이게 달라져야함.

    ten.next = (_) => thirteen;

    eleven.next = (_) => fourteen;
    twelve.next = (_) => fourteen;
    thirteen.next = (_) => fourteen;

    return one;
  }

  // Multi에서 재귀적으로 모든 leaf Actor들을 추출
  List<ActorWithParent> _extractActors(Multi multi) {
    List<ActorWithParent> actors = [];
    for (var element in multi.elements) {
      if (element is Actor) {
        actors.add(ActorWithParent(element, multi));
      } else if (element is Multi) {
        actors.addAll(_extractActors(element));
      }
    }
    return actors;
  }

  void _selectActor(ActorWithParent actorWithParent) {
    setState(() {
      final actor = actorWithParent.actor;
      final parent = actorWithParent.parent;

      // 부모별 선택 목록 초기화
      selectedByParent.putIfAbsent(parent, () => []);

      // 이미 선택된 경우 -> 비활성화
      if (selectedByParent[parent]!.contains(actor.name)) {
        selectedByParent[parent]!.remove(actor.name);

        // 선택이 모두 해제되면 lock 해제
        if (selectedByParent[parent]!.isEmpty) {
          lockedParent = null;
        }
        return;
      }

      // Multi.or인 경우: 첫 선택 시 다른 부모들 lock
      if (currentMulti != null && currentMulti!.combine == 'or') {
        if (lockedParent == null) {
          lockedParent = parent;
        }
      }

      // 선택 추가
      selectedByParent[parent]!.add(actor.name);

      // Multi.and인 경우: 모든 요소를 선택했는지 확인
      if (parent.combine == 'and') {
        final allActors = _extractActors(parent);
        final selectedCount = selectedByParent[parent]!.length;

        if (selectedCount == allActors.length) {
          // 모두 선택됨
          _completeParent(parent);
        }
      }
      // Multi.or인 경우: 부모가 Multi.or이고 그 안의 Multi.and를 완료한 경우
      else if (parent.combine == 'or') {
        // 단일 선택으로 완료
        _completeParent(parent);
      }
    });
  }

  void _completeParent(Multi parent) {
    // history에 추가
    final selected = selectedByParent[parent] ?? [];
    if (selected.isNotEmpty) {
      history.add(selected.join('/'));
    }

    // prev 결정: Multi.and는 previousStage 사용, Multi.or는 선택된 Actor
    Stage prevForNext;
    if (parent.combine == 'and') {
      // Multi.and의 경우 이전 단계(previousStage)를 prev로
      prevForNext = previousStage ?? parent;
    } else {
      // Multi.or의 경우 선택된 Actor를 prev로
      final lastSelected = selected.isNotEmpty ? selected.last : null;
      final lastActor = lastSelected != null ? _findActorByName(parent, lastSelected) : null;
      prevForNext = lastActor ?? parent;
    }

    // 다음 단계로 이동
    selectedByParent.clear();
    lockedParent = null;

    // 우선순위 1: parent.next 확인
    final parentNext = parent.next?.call(prevForNext);
    if (parentNext != null) {
      // parent를 fromStage로 전달 (다음 단계에서 previousStage가 됨)
      _moveToNext(parent, parentNext);
    }
    // 우선순위 2: currentMulti.next 확인 (nested Multi인 경우)
    else if (currentMulti != null && currentMulti!.elements.contains(parent)) {
      final currentMultiNext = currentMulti!.next?.call(prevForNext);
      if (currentMultiNext != null) {
        _moveToNext(parent, currentMultiNext);
      } else {
        currentActors = [];
      }
    }
    // 우선순위 3: currentMulti == parent인 경우
    else if (currentMulti == parent) {
      // parent의 next가 없으면 마지막 선택된 actor의 next
      final lastSelected = selected.isNotEmpty ? selected.last : null;
      final lastActor = lastSelected != null ? _findActorByName(parent, lastSelected) : null;
      if (lastActor != null) {
        final actorNext = lastActor.next?.call(lastActor);
        if (actorNext != null) {
          _moveToNext(lastActor, actorNext);
        } else {
          currentActors = [];
        }
      } else {
        currentActors = [];
      }
    } else {
      currentActors = [];
    }
  }

  Actor? _findActorByName(Multi parent, String name) {
    for (var element in parent.elements) {
      if (element is Actor && element.name == name) {
        return element;
      } else if (element is Multi) {
        final found = _findActorByName(element, name);
        if (found != null) return found;
      }
    }
    return null;
  }

  void _selectStage(Stage stage, {bool addToHistory = true}) {
    setState(() {
      if (addToHistory) {
        history.add(stage.name);
      }

      currentSingleStage = null;
      currentActors = [];
      currentMulti = null;

      final nextStage = stage.next?.call(stage);

      // 이전 단계 저장
      previousStage = stage;

      if (nextStage == null) {
        // 끝
      } else if (nextStage is Multi) {
        currentMulti = nextStage;
        selectedByParent.clear();
        lockedParent = null;
        currentActors = _extractActors(nextStage);
      } else if (nextStage is Actor) {
        // 다음이 단독 Actor -> 그 Actor를 버튼으로 표시
        currentSingleStage = nextStage;
      }
    });
  }

  void _moveToNext(Stage fromStage, Stage nextStage) {
    // 이전 단계 저장
    previousStage = fromStage;

    if (nextStage is Multi) {
      currentMulti = nextStage;
      selectedByParent.clear();
      lockedParent = null;
      currentActors = _extractActors(nextStage);
      currentSingleStage = null;
    } else if (nextStage is Actor) {
      // 다음이 Actor -> 그 Actor를 버튼으로 표시
      currentMulti = null;
      selectedByParent.clear();
      lockedParent = null;
      currentActors = [];
      currentSingleStage = nextStage;
    } else {
      currentActors = [];
      currentSingleStage = null;
    }
  }

  void _reset() {
    setState(() {
      history = [];
      currentMulti = null;
      selectedByParent.clear();
      lockedParent = null;
      currentActors = [];
      currentSingleStage = startStage;
      previousStage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Branch Structure Test'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _reset,
          ),
        ],
      ),
      body: Column(
        children: [
          // History
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.grey[200],
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'History:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(history.join(' → ')),
              ],
            ),
          ),

          // Current actors or single stage
          Expanded(
            child: currentSingleStage != null
                ? Center(
                    child: ElevatedButton(
                      onPressed: () => _selectStage(currentSingleStage!),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 24,
                        ),
                      ),
                      child: Text(
                        currentSingleStage!.name,
                        style: const TextStyle(fontSize: 18),
                      ),
                    ),
                  )
                : currentActors.isEmpty
                    ? const Center(
                        child: Text(
                          'Finished!',
                          style: TextStyle(
                              fontSize: 24, fontWeight: FontWeight.bold),
                        ),
                      )
                    : Center(
                        child: Wrap(
                          spacing: 16,
                          runSpacing: 16,
                          alignment: WrapAlignment.center,
                          children: currentActors.map((actorWithParent) {
                            final actor = actorWithParent.actor;
                            final parent = actorWithParent.parent;
                            final isSelected = selectedByParent[parent]
                                    ?.contains(actor.name) ??
                                false;
                            final isLocked =
                                lockedParent != null && lockedParent != parent;

                            return ElevatedButton(
                              onPressed: isLocked
                                  ? null
                                  : () => _selectActor(actorWithParent),
                              style: ElevatedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 24,
                                ),
                                backgroundColor:
                                    isSelected ? Colors.green : null,
                              ),
                              child: Text(
                                actor.name,
                                style: const TextStyle(fontSize: 18),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
