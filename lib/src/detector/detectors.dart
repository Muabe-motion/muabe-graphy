// enum
import 'package:reflectable/reflectable.dart';

export 'action_key.dart';

// detector
export 'common/commons.dart';
export 'event/event.dart';
export 'gesture/gestures.dart';
export 'detectors.reflectable.dart';

class DetectorReflectable extends Reflectable {
  const DetectorReflectable()
      : super(
          invokingCapability,
          metadataCapability,
          declarationsCapability,
          typeCapability,
          subtypeQuantifyCapability,
          typeRelationsCapability,
        );
}

const detectorReflectable = DetectorReflectable();

/// Graphy Editor에서 Detector 메서드를 노출하기 위한 어노테이션
///
/// Detector 클래스의 메서드에 이 어노테이션을 추가하면, Graphy Editor에서
/// 해당 메서드를 Method Chain UI를 통해 사용할 수 있습니다.
///
/// **사용 예시:**
/// ```dart
/// @PlayerExport(
///   returnType: EventStateInfo,
///   parameterTypes: {
///     'opponents': List<String>,
///   },
/// )
/// RawSign<Detector, EventStateInfo> exit({
///   required List<String> opponents,
/// }) { ... }
/// ```
class PlayerExport {
  /// `RawSign<Detector, T>`의 제네릭 타입 T를 명시
  ///
  /// **중요: RawSign을 반환하는 메서드에만 사용하세요!**
  /// TypedSign 하위 클래스(DeltaTo, OffsetTo 등)를 반환하는 메서드는
  /// returnType을 명시하지 않고 `@playerExport`만 사용해야 합니다.
  ///
  /// Reflection으로 제네릭 타입을 추출할 수 없는 경우를 대비하여,
  /// RawSign의 두 번째 제네릭 인자를 명시적으로 지정합니다.
  ///
  /// **올바른 사용:**
  /// ```dart
  /// // ✅ RawSign 반환 - returnType 명시
  /// @PlayerExport(returnType: double)
  /// RawSign<Detector, double> get getX => ...
  ///
  /// @PlayerExport(returnType: EventStateInfo)
  /// RawSign<Detector, EventStateInfo> exit({...}) => ...
  ///
  /// // ✅ TypedSign 반환 - returnType 명시 안함
  /// @playerExport
  /// DeltaTo delta({...}) => ...
  ///
  /// @playerExport
  /// OffsetTo get toDouble => ...
  /// ```
  final Type? returnType;

  /// 메서드 파라미터의 타입을 명시
  ///
  /// Reflection으로 제네릭 타입(예: `List<String>`)을 추출할 수 없는 경우,
  /// 파라미터 이름을 키로, 타입을 값으로 하는 맵을 통해 타입 정보를 제공합니다.
  ///
  /// 이 정보는 Graphy Editor의 Property Panel에서 적절한 입력 UI를
  /// 렌더링하는 데 사용됩니다.
  ///
  /// **예시:**
  /// ```dart
  /// parameterTypes: {
  ///   'opponents': List<String>,  // ListStringField UI 렌더링
  ///   'maxSize': double,           // 숫자 입력 필드 렌더링
  /// }
  /// ```
  ///
  /// **주의사항:**
  /// - Primitive 타입(int, double, String, bool)은 자동으로 추론되므로 생략 가능
  /// - 제네릭 타입(`List<T>`, `Map<K,V>`)은 반드시 명시 필요
  final Map<String, Type>? parameterTypes;

  const PlayerExport({
    this.returnType,
    this.parameterTypes,
  });
}

const playerExport = PlayerExport();

void main(List<String> args) {}
