import 'package:graphy/src/detector/detector.dart';

/// DetectorListener를 상속받아 클래스를 구현하고 하위에 TypedSign을 return하는 getter, 메소드를 구현할 때
/// 절대값, 변화값, 누적 여부에 대한 내용을 고려해야함.
///
/// 절대값 : 특정 시점에 감지된 Raw Data - ex) 터치 절대 위치, 음성 크기(데시벨)
/// 변화값 : 이전 프레임 대비 변화된 데이터 크기 - ex) 터치 위치 변경 값(ScaleGestureRecognizer -> onUpdate.delta)
///
/// Quark의 Module은 기본적을 Behavior 값을 누적하기 때문에 값의 유형에 따라 누적 여부를 선택해야함.
/// 그래야 최대, 최소값을 올바른 의미로 적용할 수 있음
///
/// Module에서 최대, 최소값은 Behavior의 관점에서 바라봐야한다는 것을 인지해야함.
/// 이러한 시각에서 절대값, 변화값, 누적 여부에 따라 총 4가지 경우가 생길 수 있음
///
/// a. 절대값 + 누적
/// b. 절대값 + 비누적
/// c. 변화값 + 누적
/// d. 변화값 + 비누적
///
/// 이때 가장 이상적인 케이스는 b, c
/// 절대값은 이미 변화값+누적의 의미를 담고 있기 때문에 절대값 + 누적은 중복 연산으로
/// 의도하지 않은 큰 값으로 결과가 튈 수 있음
///
/// 터치 드래그를 예로
/// b의 경우 최대,최소 의미 = 스크린 상에서 손가락의 이동 범위
/// c의 경우 최대, 최소 의미 = 손가락 이동 경로의 총 합의 범위
///   => 초기 값이 0일 경우 b = c 의 관계가 성립함
///
///
/// 이러한 내용을 바탕으로 각 Action 생성 메소드는 Action의 유형에 따라
/// 누적 여부(bool)의 default(accumulate) 값이 다를 수 있음
///
/// - DragGesture.delta => accumulate : true (변화값이기 때문)
/// - DragGesture.position => accumulate : false(절대값이기 때문)
abstract class DetectorListener<T extends Detector> {
  final T detector;

  DetectorListener(
    this.detector,
  );

  String get protocol;

  String getFullProtocol(
    String functionProtocol, [
    bool? accumulate,
    bool? reverse,
    String? additional,
  ]) {
    return '$protocol::$functionProtocol::$accumulate::$reverse::$additional';
  }
}
